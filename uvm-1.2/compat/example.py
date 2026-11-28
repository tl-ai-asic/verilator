#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Tao Liu
# SPDX-License-Identifier: Apache-2.0

"""Translate the simulator steps in the bundled UVM 1.1b example recipes."""

from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import run


def simulate(cwd, argv):
    args = iter(argv)
    log = cwd / 'vcs.log'
    passed = []
    for arg in args:
        if arg == '-l':
            log = cwd / next(args)
        else:
            passed.append(arg)
    code = run.command([cwd / '.verilator-model/Vuvm', *run.runtime_args(passed, cwd)],
                       cwd, log, run.EXAMPLE_TIMEOUT)
    print(run.read(log), end='')
    return code if code is not None else 124


def compile_example(cwd, argv):
    args = iter(argv)
    options = []
    sources = []
    sim_args = []
    run_after_build = False
    for arg in args:
        if arg in ('-sverilog', '+acc', '+vpi', '-timescale=1ns/1ns'):
            continue
        if arg == '-CFLAGS':
            flag = next(args)
            if flag != '-DVCS':
                options.extend(('-CFLAGS', flag))
        elif arg == '-R':
            run_after_build = True
        elif arg in ('-f', '-F'):
            options.extend((arg, next(args)))
        elif arg.startswith(('+incdir+', '+define+', '+verilog1995ext+')):
            if arg.startswith('+verilog1995ext+'):
                options.extend(('+1364-1995ext+' + arg.split('+')[-1],))
            else:
                options.append(arg)
        elif arg.startswith('+'):
            sim_args.append(arg)
        elif Path(arg).suffix in ('.sv', '.svh', '.v'):
            sources.append(arg)
        elif Path(arg).name != 'uvm_dpi.cc':
            print(f'Adapter does not support compile argument {arg}')
            return 2
    if cwd == run.UVMLIB / 'examples/simple/registers/models/coverage':
        options.append('--coverage-user')
    log = cwd / 'verilator-compile.log'
    result = run.compile_model(cwd, cwd / '.verilator-model', log, sources, options, 2)
    print(run.read(log), end='')
    if result != 0:
        return result if result is not None else 124
    wrapper = cwd / 'simv'
    if not wrapper.exists():
        wrapper.symlink_to(Path(__file__).resolve())
    if run_after_build:
        return simulate(cwd, sim_args)
    return 0


if __name__ == '__main__':
    action = simulate if Path(sys.argv[0]).name == 'simv' else compile_example
    sys.exit(action(Path.cwd(), sys.argv[1:]))
