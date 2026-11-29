#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Tao Liu
# SPDX-License-Identifier: Apache-2.0

"""Run the bundled Accellera UVM 1.2 regression with Verilator."""

import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
import os
from pathlib import Path
import re
import resource
import shlex
import shutil
import signal
import subprocess
import sys
import tempfile
from threading import Lock
import time

HERE = Path(__file__).resolve().parent
SOURCE_ROOT = HERE.parent
CHECKOUT = HERE / 'upstream'
COMPAT = HERE / 'compat'
HDL_BACKEND = SOURCE_ROOT / 'test_regress/t/uvm/v2017_1_0/dpi'
COMPILE_TIMEOUT = 240
RUN_TIMEOUT = int(os.environ.get('UVM_REGRESSION_RUN_TIMEOUT', '45'))
EXAMPLE_TIMEOUT = int(os.environ.get('UVM_REGRESSION_EXAMPLE_TIMEOUT', '150'))
VHDL_BACKDOOR_EXAMPLES = ('70regs/30bkdr/01hdl-vhdl', '70regs/30bkdr/02vhdl')
VERILATOR = Path(os.environ.get('UVM_REGRESSION_VERILATOR', SOURCE_ROOT / 'bin/verilator'))
ENV = os.environ.copy()
for name in ('VERILATOR_ROOT', 'VERILATOR_BIN', 'MAKEFLAGS'):
    ENV.pop(name, None)
ENV.setdefault('CCACHE_DIR', str(Path(tempfile.gettempdir()) / 'accellera-uvm12-regression-ccache'))
ENV.setdefault('CCACHE_MAXSIZE', '8G')
ENV.update(PATH=str(COMPAT) + os.pathsep + ENV['PATH'])


def set_run_directory(path):
    global RUN_DIR, UVMLIB, TESTS
    RUN_DIR = path
    UVMLIB = RUN_DIR / 'work/distrib'
    TESTS = RUN_DIR / 'work/tests'
    ENV.update(UVM_HOME=str(UVMLIB), UVM_REGRESSION_WORK_DIR=str(RUN_DIR))


if 'UVM_REGRESSION_WORK_DIR' in ENV:
    set_run_directory(Path(ENV['UVM_REGRESSION_WORK_DIR']))


def command(args, cwd, log, timeout):
    with log.open('w') as out:
        out.write(f'$ {shlex.join(map(str, args))}\n')
        out.flush()
        with subprocess.Popen(args, cwd=cwd, env=ENV, stdout=out, stderr=subprocess.STDOUT,
                              start_new_session=True) as proc:
            try:
                return proc.wait(timeout=timeout)
            except subprocess.TimeoutExpired:
                os.killpg(proc.pid, signal.SIGKILL)
                proc.wait()
                out.write(f'\nTimed out after {timeout} seconds\n')
                return None


def read(path):
    return path.read_text(errors='replace') if path.exists() else ''


def args_file(path):
    return shlex.split(read(path), comments=True)


def runtime_args(args, cwd):
    args = iter(args)
    for arg in args:
        if arg in ('-f', '-F'):
            # The old VCS DPI expects a proprietary nested argv representation.
            yield from runtime_args(args_file(cwd / next(args)), cwd)
        else:
            yield arg


def compile_model(cwd, model, log, sources, options, jobs):
    flags = ['--binary', '--timing', '--assert', '-Wno-fatal', '--timescale', '1ns/1ns',
             '--vpi', str(COMPAT / 'hdl_visibility.vlt'), '--prefix', 'Vuvm', '--Mdir', str(model),
             '-j', str(jobs), '--output-split', '0', '-MAKEFLAGS', 'OPT_FAST=-O0 OPT_SLOW=-O0 OPT_GLOBAL=-O0',
             f'+incdir+{UVMLIB / "src"}', '+incdir+.', '-CFLAGS',
             f'-I{COMPAT} -I{UVMLIB / "src/dpi"} -I{HDL_BACKEND}']
    if not any(arg in ('-DUVM_NO_DPI', '+define+UVM_NO_DPI') for arg in options):
        sources = [*sources, str(COMPAT / 'uvm_dpi.cc')]
    return command([VERILATOR, *flags, *options, *sources], cwd, log, COMPILE_TIMEOUT)


def expected_error(lines, cwd, marker):
    diagnostics = [re.match(r'^(?:%Error[^:]*: |\[.*?\] %Error[^:]*: )(.+?):(\d+):', line)
                   for line in lines]
    locations = [match.groups() for match in diagnostics if match]
    return bool(locations) and all(
        (int(row) <= len(source) and marker in source[int(row) - 1])
        for filename, row in locations if (source := read(cwd / filename).splitlines())
    ) and all(read(cwd / filename) for filename, _ in locations)


def verdict(log, code, cwd):
    if code is None:
        return 'timeout', 'simulation timed out'
    if 'UVM TEST FAILED' in log:
        return 'run-fail', 'UVM TEST FAILED'
    expected = re.findall(r'UVM TEST EXPECT (\d+) UVM_ERROR', log)
    summary = re.findall(r'^UVM_(ERROR|FATAL)\s*:\s*(\d+)\s*$', log, re.M)
    counts = {name: int(count) for name, count in summary}
    if counts.get('ERROR', 0) != (int(expected[-1]) if expected else 0):
        return 'run-fail', f'UVM_ERROR count {counts.get("ERROR")}'
    if code == 0 and 'UVM TEST PASSED' in log and {'ERROR', 'FATAL'} <= counts.keys():
        return 'pass', 'UVM pass marker and report summary'
    if expected_error(log.splitlines(), cwd, 'UVM TEST RUN-TIME FAILURE'):
        return 'pass', 'expected simulation diagnostic'
    if code:
        return 'run-fail', f'simulation exit {code}'
    return 'run-fail', 'missing UVM pass marker or report summary'


PERL_CHECK = r'''
($testdir,$log,$uvm_home,$tool,$fout,$script) = @ARGV;
$post_test = 0;
$opt_d = 1;
$result = do $script;
if (!defined($result) || $@) {
    print STDERR "Invalid script $script\n", $@ || $!;
    exit 2;
}
print "$post_test\n" if $post_test;
exit($result eq '0' ? 0 : 1);
'''
EXAMPLE_LOCKS = {}
EXAMPLE = re.compile(r'return\s+&make_example\("([^"]+)"(?:\s*,\s*"([^"]+)")?', re.S)


def run_case(case, jobs):
    start = time.monotonic()
    cwd = TESTS / case
    logs = RUN_DIR / 'test-logs' / case
    logs.mkdir(parents=True, exist_ok=True)
    model = logs / 'model'
    try:
        if case == '11tlm/20tlm2/80examples/systemC/user':
            status, detail = 'blocked', 'example uses a vendor SystemC co-simulation harness'
        elif case.startswith(VHDL_BACKDOOR_EXAMPLES):
            status, detail = 'blocked', 'mixed-language recipe requires a VHDL simulator'
        elif (cwd / 'test.pl').exists():
            status, detail = run_script(cwd, logs)
        else:
            options = []
            extra_plusargs = []
            compile_args = iter(args_file(cwd / 'vcs.comp.args') + args_file(cwd / 'test.defines'))
            for arg in compile_args:
                if arg == '-P' and case == '70regs/30bkdr/01hdl':
                    assert next(compile_args) == 'pli.tab'
                    options.extend((str(COMPAT / 'hdl_force.vlt'), '--autoflush'))
                elif arg == '-ntb_opts' and case == '00basic/90Mantis/4923':
                    assert next(compile_args) == 'check=all'
                elif arg.startswith('+UVM_'):
                    extra_plusargs.append(arg)
                elif arg != '+access+rw':  # Visibility is configured in hdl_visibility.vlt.
                    options.append(arg)
            args = list(runtime_args(['+UVM_TESTNAME=test', *extra_plusargs,
                                      *args_file(cwd / 'vcs.run.args'),
                                      *args_file(cwd / 'test.plusargs')], cwd))
            compile_log = logs / 'compile.log'
            run_log = logs / 'run.log'
            code = compile_model(cwd, model, compile_log,
                                 [str(UVMLIB / 'src/uvm.sv'), 'test.sv'], options, jobs)
            if code is None:
                status, detail = 'timeout', 'build timed out'
            elif code:
                diagnostics = read(compile_log).splitlines()
                if expected_error(diagnostics, cwd, 'UVM TEST COMPILE-TIME FAILURE'):
                    status, detail = 'pass', 'expected compiler diagnostic'
                else:
                    first = next((line for line in diagnostics if line.startswith('%Error') or
                                  ' error:' in line), f'build exit {code}')
                    status, detail = 'build-fail', first
            else:
                code = command([model / 'Vuvm', *args], cwd, run_log, RUN_TIMEOUT)
                if code == 0 and (cwd / 'post_test.pl').exists():
                    status, detail = check_script(cwd, logs, 'post_test.pl', run_log)
                else:
                    status, detail = verdict(read(run_log), code, cwd)
    except (OSError, ValueError, StopIteration) as error:
        status, detail = 'harness-error', str(error)
    finally:
        if model.is_dir():
            shutil.rmtree(model)
    return {'test': case, 'status': status, 'detail': detail,
            'seconds': round(time.monotonic() - start, 2)}


def check_script(cwd, logs, filename, run_log=None):
    logfile = logs / ('post.log' if run_log else 'script.log')
    reference_tool = 'verilator'
    script_input = logfile
    if run_log:
        # Legacy checkers locate goldens and generated files next to the run log.
        script_input = cwd / 'simv.log'
        shutil.copy2(run_log, script_input)
        # Post-process the Verilator output through the legacy VCS log slot.
        reference_tool = 'vcs'
    code = command(['perl', '-e', PERL_CHECK, str(cwd), str(script_input),
                    str(UVMLIB), reference_tool, str(logs / 'script.fails'), str(cwd / filename)],
                   cwd, logfile, RUN_TIMEOUT)
    if run_log:
        for pattern in ('*.df', '*.diff', '*.post', 'diff.log'):
            for diff in cwd.glob(pattern):
                shutil.copy2(diff, logs / diff.name)
    if code is None:
        return 'timeout', f'{filename} timed out'
    if code == 2:
        return 'harness-error', f'{filename} could not run'
    return ('pass' if code == 0 else 'check-fail', f'{filename} returned {code}')


def run_script(cwd, logs):
    example = EXAMPLE.search(read(cwd / 'test.pl'))
    if not example:
        return check_script(cwd, logs, 'test.pl')
    target, opts = example.groups()
    example_dir = (cwd / target.replace('$uvm_home', str(UVMLIB))).resolve()
    if not (example_dir / 'Makefile.vcs').exists():
        return 'blocked', 'no VCS example recipe to translate'
    # Multiple recipes can share the same example directory.
    with EXAMPLE_LOCKS.setdefault(example_dir, Lock()):
        return run_example(example_dir, logs, opts)


def run_example(example_dir, logs, opts):
    logfile = logs / 'example.log'
    code = command(['make', '-f', 'Makefile.vcs', f'UVM_HOME={UVMLIB}', 'TEST=test',
                    'URG=verilator-coverage-summary', *shlex.split(opts or ''), 'all'], example_dir, logfile, COMPILE_TIMEOUT * 4)
    if (example_dir / '.verilator-model').exists():
        shutil.rmtree(example_dir / '.verilator-model')
    if (example_dir / 'simv').is_symlink():
        (example_dir / 'simv').unlink()
    for path in sorted([*example_dir.glob('*.log'), *example_dir.glob('coverage.dat')]):
        if path.is_file():
            shutil.copy2(path, logs / ('recipe-' + path.name))
    output = read(logfile)
    if code is None or re.search(r'^Timed out after ', output, re.M):
        return 'timeout', next((line for line in output.splitlines()
                                if line.startswith('Timed out after ')), 'example timed out')
    if 'Adapter does not support' in output:
        return 'blocked', next(line for line in output.splitlines() if 'Adapter does not support' in line)
    if code:
        return 'example-fail', next((line for line in output.splitlines() if line.startswith('%Error')),
                                   'example build, simulation or Makefile check failed')
    return 'pass', 'example Makefile completed using the Verilator adapter'


def discover_cases(match, name):
    return sorted(str(path.parent.relative_to(CHECKOUT / 'tests'))
                  for path in (CHECKOUT / 'tests').rglob(name)
                  if path.is_file() and match in str(path.relative_to(CHECKOUT / 'tests')))


def main(*, case_filter=None):
    global VERILATOR
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--stage', choices=('sv', 'scripts', 'all'), default='all')
    parser.add_argument('--workers', type=int, default=8)
    parser.add_argument('--build-jobs', type=int, default=2)
    parser.add_argument('--match', default='', help='select paths containing this string')
    parser.add_argument('--case-list', type=Path, help='select test directories listed in a file')
    parser.add_argument('--list', action='store_true', help='print the selected cases and exit')
    parser.add_argument('--label', default='run', help='prefix for the new results directory')
    parser.add_argument('--verilator', type=Path, default=VERILATOR,
                        help='Verilator launcher path, defaulting to this checkout')
    parser.add_argument('--output-dir', type=Path, default=HERE / 'out',
                        help='directory in which to create a fresh run directory')
    options = parser.parse_args()
    if not re.fullmatch(r'[a-zA-Z0-9_-]+', options.label):
        parser.error('use letters, digits, underscores, or hyphens for --label')
    if options.workers < 1 or options.build_jobs < 1:
        parser.error('--workers and --build-jobs must be positive')

    sv = discover_cases(options.match, 'test.sv') if options.stage != 'scripts' else []
    scripts = discover_cases(options.match, 'test.pl') if options.stage != 'sv' else []
    if case_filter is not None:
        sv = [case for case in sv if case_filter(case)]
        scripts = [case for case in scripts if case_filter(case)]
    if options.case_list:
        selected = set(options.case_list.read_text().splitlines())
        unknown = selected - set(sv) - set(scripts) - {''}
        if unknown:
            parser.error(f'test directories outside this selection: {", ".join(sorted(unknown))}')
        sv = [case for case in sv if case in selected]
        scripts = [case for case in scripts if case in selected]
    total = len(sv) + len(scripts)
    if not total:
        parser.error('no test cases match the selection')
    if options.list:
        print('\n'.join([*sv, *scripts]))
        return 0

    VERILATOR = options.verilator.expanduser().resolve()
    if not VERILATOR.is_file() or not os.access(VERILATOR, os.X_OK):
        parser.error(f'Verilator launcher is missing or not executable: {VERILATOR}')
    ENV['UVM_REGRESSION_VERILATOR'] = str(VERILATOR)
    try:
        version = subprocess.run([VERILATOR, '--version'], env=ENV, check=True, timeout=15,
                                 stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    except subprocess.CalledProcessError as error:
        parser.error(f'Verilator did not start. Build the checkout or set --verilator.\n{error.stdout.strip()}')
    except (OSError, subprocess.TimeoutExpired) as error:
        parser.error(f'Verilator did not start: {error}')
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    output_dir = options.output_dir.expanduser().resolve()
    output_dir.mkdir(parents=True, exist_ok=True)
    set_run_directory(Path(tempfile.mkdtemp(prefix=options.label + '-', dir=output_dir)))
    for name in ('tests', 'distrib'):
        shutil.copytree(CHECKOUT / name, RUN_DIR / 'work' / name)
    print(version.stdout.strip(), flush=True)
    print(f'Results directory: {RUN_DIR}', flush=True)

    counts = Counter()
    accepted_statuses = ('pass',) if case_filter is not None else ('pass', 'blocked')
    unexpected = 0
    with (RUN_DIR / 'results.jsonl').open('w') as output:
        def record(result):
            nonlocal unexpected
            case, status = result['test'], result['status']
            if case.startswith('XXfail/'):
                result['failure_control'] = True
                if status in ('pass', 'blocked', 'timeout'):
                    unexpected += 1
            elif status not in accepted_statuses:
                unexpected += 1
            counts[status] += 1
            output.write(json.dumps(result) + '\n')
            output.flush()
            print(f'[{sum(counts.values())}/{total}] {status} {case}', flush=True)

        for cases, worker_count in ((sv, options.workers), (scripts, min(4, options.workers))):
            if not cases:
                continue
            with ThreadPoolExecutor(max_workers=worker_count) as workers:
                pending = [workers.submit(run_case, case, options.build_jobs) for case in cases]
                for future in as_completed(pending):
                    record(future.result())
    print(dict(sorted(counts.items())), flush=True)
    return int(bool(unexpected))


if __name__ == '__main__':
    sys.exit(main())
