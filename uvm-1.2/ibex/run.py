#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 the Verilator contributors
# SPDX-License-Identifier: LGPL-3.0-only OR Artistic-2.0
"""Run the Ibex core UVM add test against the Spike instruction scoreboard."""

import argparse
import os
from pathlib import Path
import re
import shlex
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
PACKAGES = ['riscv-riscv', 'riscv-disasm', 'riscv-fdt', 'riscv-fesvr']


def replace_once(text, original, replacement):
    if text.count(original) != 1:
        raise ValueError(f"Expected one occurrence of {original!r} in the upstream input")
    return text.replace(original, replacement)


def checked_log(command, cwd, env, log, timeout=None):
    print(f"Running {command[0]} (log {log})", flush=True)
    with log.open('w') as stream:
        print(shlex.join(map(str, command)), file=stream, flush=True)
        subprocess.run(command, cwd=cwd, env=env, stdout=stream, stderr=subprocess.STDOUT,
                       timeout=timeout, check=True)


def run(args):
    ibex = args.ibex.resolve()
    dv = ibex / 'dv/uvm/core_ibex'
    vendor = ibex / 'vendor'
    work = args.out.resolve()
    work.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, PRJ_DIR=str(ibex), LOWRISC_IP_DIR=str(vendor / 'lowrisc_ip'),
               VERILATOR_ROOT=str(ROOT), SIM_DIR=str(work))
    if args.spike_prefix:
        prefix = args.spike_prefix.resolve()
        env['PKG_CONFIG_PATH'] = os.pathsep.join([str(prefix / 'lib/pkgconfig'),
                                                  env.get('PKG_CONFIG_PATH', '')])

    def pkg_config(flag):
        return shlex.split(subprocess.check_output(['pkg-config', flag, *PACKAGES], env=env,
                                                   text=True))

    includes = pkg_config('--cflags')
    libraries = pkg_config('--libs')
    directed = dv / 'directed_tests'
    elf, binary = work / 'add.elf', work / 'add.bin'
    checked_log([os.getenv('RISCV_GCC', 'riscv32-unknown-elf-gcc'), '-march=rv32imc_zicsr_zifencei',
                 '-mabi=ilp32', '-static', '-mcmodel=medany', '-fvisibility=hidden', '-nostdlib',
                 '-nostartfiles', f'-I{directed}', f'-I{vendor}/riscv-test-env',
                 f'-I{vendor}/riscv-test-env/p', f'-I{vendor}/riscv-tests/isa/macros/scalar',
                 '-T', directed / 'link.ld', vendor / 'riscv-tests/isa/rv32ui/add.S', '-o', elf],
                work, env, work / 'assemble.log')
    subprocess.run([os.getenv('RISCV_OBJCOPY', 'riscv32-unknown-elf-objcopy'), '-O', 'binary',
                    elf, binary], cwd=work, env=env, check=True)

    # Keep the upstream source tree pristine. Retain a time-zero named event in either process order.
    clock_source = vendor / 'lowrisc_ip/dv/sv/common_ifs/clk_rst_if.sv'
    clock = work / 'clk_rst_if.sv'
    clock.write_text(replace_once(clock_source.read_text(), '@set_active_called;',
                                  'wait (set_active_called.triggered);'))
    filelist = (dv / 'ibex_dv.f').read_text()
    filelist = replace_once(filelist, '${LOWRISC_IP_DIR}/dv/sv/common_ifs/clk_rst_if.sv', str(clock))
    date = work / 'date.o'
    filelist = replace_once(filelist, '${PRJ_DIR}/dv/uvm/core_ibex/common/date.c', str(date))
    sources = work / 'core.f'
    sources.write_text(filelist)
    checked_log([*shlex.split(os.getenv('CC', 'cc')), '-std=c11', '-c', dv / 'common/date.c',
                 '-o', date], work, env, work / 'date.log')

    cflags = shlex.split(os.getenv('CPPFLAGS', '')) + shlex.split(os.getenv('CXXFLAGS', ''))
    objects = []
    for line in (dv / 'ibex_dv_cosim_dpi.f').read_text().splitlines():
        line = line.strip()
        if not line or line.startswith('//'):
            continue
        source = ibex / line.removeprefix('${PRJ_DIR}/')
        obj = work / source.with_suffix('.o').name
        checked_log([*shlex.split(os.getenv('CXX', 'c++')), '-std=c++17', '-fPIC', '-O2',
                     *cflags, f'-I{ROOT}/include/vltstd', f'-I{ibex}/dv/cosim', *includes,
                     '-c', source, '-o', obj], work, env, obj.with_suffix('.log'))
        objects.append(str(obj))

    uvm = ROOT / 'uvm-1.2/upstream/distrib/src'
    compat = ROOT / 'uvm-1.2/compat'
    dpi = ROOT / 'test_regress/t/uvm/v2017_1_0/dpi'
    top = 'core_ibex_tb_top'
    model = work / 'model'
    checked_log([ROOT / 'bin/verilator', '--binary', '--timing', '--x-initial-edge', '--assert',
                 '--vpi', '-UVERILATOR', '--timescale', '1ns/10ps', '-Wno-fatal', '--top-module',
                 top, '--Mdir', model, '-j', str(args.jobs), '-MAKEFLAGS',
                 'CFG_WITH_CCWARN=no OPT_FAST=-O0 OPT_SLOW=-O0', '+define+UVM_NO_DEPRECATED',
                 '+define+UVM_REGEX_NO_DPI', f'+incdir+{uvm}', '+define+DM_ADDR=1A11_0000',
                 '+define+DM_ADDR_MASK=0000_0FFF', '+define+BOOT_ADDR=8000_0000',
                 '+define+DEBUG_MODE_HALT_ADDR=8000_0000',
                 '+define+DEBUG_MODE_EXCEPTION_ADDR=8000_0008', '-GPMPEnable=1',
                 '-f', dv / 'ibex_dv_defines.f', uvm / 'uvm_pkg.sv', '-f', sources,
                 '-CFLAGS', shlex.join([f'-I{compat}', f'-I{uvm}/dpi', f'-I{dpi}']),
                 compat / 'uvm_dpi.cc', '-LDFLAGS', shlex.join(objects + libraries)],
                ibex, env, work / 'build.log')

    log = work / 'simulation.log'
    checked_log([model / ('V' + top), f'+verilator+seed+{args.seed}', '+UVM_VERBOSITY=UVM_LOW',
                 '+UVM_TESTNAME=core_ibex_base_test', '+enable_ibex_fcov=1', f'+bin={binary}',
                 '+signature_addr=8ffffffc', f'+ibex_tracer_file_base={work}/rtl',
                 f'+cosim_log_file={work}/spike.log'], work, env, log, timeout=args.timeout)
    output = log.read_text(errors='replace')
    matched = re.search(r'Co-simulation matched\s+(\d+) instructions', output)
    markers = ['Test done due to RISCV-DV handshake (payload=TEST_PASS)', '--- RISC-V UVM TEST PASSED ---']
    for severity in ('WARNING', 'ERROR', 'FATAL'):
        if not re.search(rf'^UVM_{severity}\s*:\s*0\s*$', output, re.MULTILINE):
            raise ValueError(f"Missing zero UVM_{severity} count in {log}")
    if not all(marker in output for marker in markers) or not matched or int(matched[1]) == 0:
        raise ValueError(f"Missing passing signature or matched Spike instructions in {log}")
    print(f"PASS core_ibex add seed {args.seed}: Spike matched {matched[1]} instructions")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--ibex', required=True, type=Path)
    parser.add_argument('--spike-prefix', type=Path, help="lowRISC Spike installation")
    parser.add_argument('--out', required=True, type=Path)
    parser.add_argument('--jobs', default=4, type=int)
    parser.add_argument('--seed', default=1, type=int)
    parser.add_argument('--timeout', default=300, type=int, help='simulation wall-clock seconds')
    args = parser.parse_args()
    if min(args.jobs, args.seed, args.timeout) < 1:
        parser.error("jobs, seed and timeout must be positive")
    try:
        run(args)
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        sys.exit(str(error))


if __name__ == '__main__':
    main()
