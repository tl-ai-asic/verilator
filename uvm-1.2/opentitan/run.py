#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 lowRISC contributors
# Copyright lowRISC contributors (OpenTitan project).
# Licensed under the Apache License, Version 2.0, see LICENSE for details.
# SPDX-License-Identifier: Apache-2.0
"""Build and run an OpenTitan IP UVM test using the Verilator fork's UVM 1.2.

See README.md for the OpenTitan revision and prerequisites.
"""

import argparse
import json
import os
import re
from pathlib import Path
import shlex
import shutil
import subprocess
import sys


HERE = Path(__file__).resolve().parent


def run(command, cwd, env, log, timeout=None):
    print(f"{shlex.join(map(str, command))}\nLog: {log}", flush=True)
    with log.open("w") as output:
        try:
            result = subprocess.run(command, cwd=cwd, env=env, stdout=output,
                                    stderr=subprocess.STDOUT, timeout=timeout)
        except subprocess.TimeoutExpired:
            print(f"Simulation timed out after {timeout} seconds. See {log}", file=sys.stderr)
            raise SystemExit(124) from None
    if result.returncode:
        print("\n".join(log.read_text(errors="replace").splitlines()[-25:]), file=sys.stderr)
        raise SystemExit(result.returncode)


def guard_quoted_scopes(work, sources, selection):
    if not selection:
        return {}
    # IEEE 1800 20.12 requires a hierarchical identifier for each assertion scope.
    # Fail the nominal test if it tries to use a simulator-specific string operand.
    pattern = re.compile(r'(?m)^([ \t]*)\$assert(?:off|on)\(\s*\d+\s*,\s*"[^"\n]+"\s*\);')
    overlay = work.parent / "nominal-sources"
    replacements = {}
    sites = 0
    for source in sources:
        if not Path(source).match(selection["files"]):
            continue
        text, matches = pattern.subn(r'\1$fatal(1, "Quoted assertion scope reached in nominal smoke");',
                                     (work / source).read_text())
        if matches:
            destination = overlay / source
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_text(text)
            replacements[source] = f'"{destination}"'
            sites += matches
    if sites != selection["sites"]:
        raise ValueError(f"Expected {selection['sites']} quoted assertion controls, found {sites}")
    return replacements


def simulation_filelist(work, core, vroot, env, cflags=(), sec_cm_bind_tops=None, quoted_scopes=None):
    filelist = work / (core.replace(":", "_") + ".scr")
    lines = filelist.read_text().splitlines()
    # The sec_cm core exports separate top-level bind modules. DVSim elaborates
    # only the ones listed in the IP configuration's sim_tops.
    if sec_cm_bind_tops is not None:
        wrappers = {line: Path(line).stem for line in lines
                    if Path(line).match("lowrisc_dv_sec_cm_*/sec_cm_*_bind.sv")}
        missing = set(sec_cm_bind_tops) - set(wrappers.values())
        if missing:
            raise ValueError(f"Missing sec_cm bind tops in {filelist}: {sorted(missing)}")
        lines = [line for line in lines if line not in wrappers or wrappers[line] in sec_cm_bind_tops]
    sources = [line for line in lines if line.endswith(".c") and (work / line).is_file()]
    if not sources and sec_cm_bind_tops is None and not quoted_scopes:
        return filelist

    # FuseSoC's file-list backend mixes DPI C sources with SystemVerilog. Build the
    # C files in their declared language and link the objects into the simulation.
    objdir = work.parent / "dpi-objects"
    objdir.mkdir(exist_ok=True)
    incdirs = [f"-I{path}" for line in lines if line.startswith("+incdir+")
               for path in line.split("+")[2:]]
    objects = {}
    cc = shlex.split(env.get("CC") or "cc")
    for index, source in enumerate(sources):
        obj = objdir / f"{index}-{Path(source).stem}.o"
        run([*cc, "-std=c11", "-fPIC", f"-I{vroot / 'include/vltstd'}", *incdirs,
             *cflags, "-c", source, "-o", obj], work, env, obj.with_suffix(".log"))
        objects[source] = f'"{os.path.relpath(obj, work)}"'
    objects.update(guard_quoted_scopes(work, lines, quoted_scopes))
    # Paths in -f files are relative to the simulation working directory.
    cooked = work / "verilator-dpi.scr"
    cooked.write_text("\n".join(objects.get(line, line) for line in lines) + "\n")
    return cooked


def smoke_sequence_options(work, case):
    selection = case.get("sequence_list")
    if not selection:
        return []
    original = work / selection["path"]
    sequences = original.read_text()
    for name in selection["omit"]:
        include = f'`include "{name}"\n'
        if sequences.count(include) != 1:
            raise SystemExit(f"Expected one include of {name} in {original}")
        sequences = sequences.replace(include, "")
    # Prefer this list during include lookup and keep the FuseSoC export intact.
    overlay = work.parent / "smoke-sequences"
    overlay.mkdir(exist_ok=True)
    (overlay / original.name).write_text(sequences)
    return [f"+incdir+{overlay}"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    cases = json.loads((HERE / "smoke.json").read_text())["tests"]
    parser.add_argument("--opentitan", required=True, type=Path)
    parser.add_argument("--verilator-root", type=Path, default=HERE.parents[1])
    parser.add_argument("test", choices=sorted(cases))
    parser.add_argument("--build-dir", type=Path)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--timeout", type=int, default=1800, help="Simulation wall time in seconds")
    args = parser.parse_args()
    if args.jobs < 1 or args.timeout < 1 or not 1 <= args.seed < 2**31:
        parser.error("use positive jobs, timeout and a seed from 1 to 2147483647")
    root = args.opentitan.resolve()
    case = cases[args.test]
    vroot = args.verilator_root.resolve()
    uvm = vroot / "uvm-1.2/upstream/distrib/src"
    compat = vroot / "uvm-1.2/compat"
    backend = vroot / "test_regress/t/uvm/v2017_1_0/dpi"
    env = dict(os.environ, VERILATOR_ROOT=str(vroot))
    env["PYTHONPATH"] = os.pathsep.join(filter(None, [str(root / "util"), env.get("PYTHONPATH")]))
    fusesoc = shutil.which("fusesoc")
    if not fusesoc or not (vroot / "bin/verilator_bin").is_file() or not (uvm / "uvm_pkg.sv").is_file():
        parser.error("activate the OpenTitan FuseSoC environment and supply the built Verilator checkout")
    if not shutil.which("z3"):
        parser.error("z3 must be on PATH")
    ip = case["ip"]
    core = case.get("core", f"lowrisc:dv:{ip}_sim:0.1")
    sequence = case.get("sequence", f"{args.test}_vseq")
    out = (args.build_dir or root / "build" / "verilator-uvm" / ip).resolve()
    out.mkdir(parents=True, exist_ok=True)
    env["XDG_CACHE_HOME"] = str(out / "cache")
    work = out / "fusesoc"
    # Use the core's native file-list backend so its RTL, bind files, and RAL generators
    # are precisely the ones selected by the project's simulation target.
    run([fusesoc, "--cores-root", "hw", "run", "--target=sim",
         "--mapping=lowrisc:prim_generic:all:0.1", f"--work-root={work}", "--setup",
         core], root, env, out / "fusesoc.log")
    cflags = []
    link_args = []
    if packages := case.get("dpi_packages"):
        pkg_config = shutil.which("pkg-config")
        if not pkg_config:
            parser.error(f"install pkg-config and the DPI packages {', '.join(packages)}")
        try:
            cflags = shlex.split(subprocess.check_output([pkg_config, "--cflags", *packages],
                                                        env=env, text=True))
            libraries = shlex.split(subprocess.check_output([pkg_config, "--libs", *packages],
                                                           env=env, text=True))
        except subprocess.CalledProcessError:
            parser.error(f"pkg-config could not find the DPI packages {', '.join(packages)}")
        link_args = ["-LDFLAGS", shlex.join(libraries)]
    filelist = simulation_filelist(work, core, vroot, env, cflags, case.get("sec_cm_bind_tops"),
                                  case.get("quoted_scopes"))
    model = out / "model"
    sequence_options = smoke_sequence_options(work, case)
    visibility = [HERE / "visibility.vlt", *(HERE / name for name in case.get("visibility", []))]
    # The upstream VERILATOR preprocessor branch selects the non-UVM RTL-only flow.
    run([vroot / "bin/verilator", "--binary", "--timing", "--assert", "-UVERILATOR",
         "--vpi", *visibility, *sequence_options,
         "--timescale", "1ns/1ps", "-Wno-fatal",
         "--top-module", "tb", "--Mdir", model, "-j", str(args.jobs),
         "-MAKEFLAGS", "CFG_WITH_CCWARN=no OPT_FAST=-O0 OPT_SLOW=-O0",
         "+define+UVM", "+define+UVM_NO_DEPRECATED", "+define+UVM_REGEX_NO_DPI",
         "+define+UVM_REG_ADDR_WIDTH=32",
         "+define+UVM_REG_DATA_WIDTH=32", "+define+UVM_REG_BYTENABLE_WIDTH=4",
         "+define+SIMULATION", "+define+DUT_HIER=tb.dut", *case.get("build_opts", []), f"+incdir+{uvm}",
         "-CFLAGS", shlex.join([f"-I{compat}", f"-I{uvm / 'dpi'}", f"-I{backend}"]),
         *link_args, uvm / "uvm_pkg.sv", "-f", filelist, compat / "uvm_dpi.cc"],
        work, env, out / "compile.log")
    logfile = out / f"{args.test}-{args.seed}.log"
    test_class = case.get("test_class", f"{ip}_base_test")
    run([model / "Vtb", f"+verilator+seed+{args.seed}", f"+UVM_TESTNAME={test_class}",
         f"+UVM_TEST_SEQ={sequence}", "+UVM_VERBOSITY=UVM_MEDIUM", "+smoke_test=1",
         *case.get("run_opts", [])], work, env, logfile, args.timeout)
    report = logfile.read_text(errors="replace")
    severities = dict(re.findall(r"^UVM_(WARNING|ERROR|FATAL)\s*:\s*(\d+)\s*$", report, re.M))
    if (severities != {"WARNING": "0", "ERROR": "0", "FATAL": "0"}
            or "TEST PASSED CHECKS" not in report.splitlines() or "TEST FAILED CHECKS" in report
            or f"Finished test sequence {sequence}" not in report):
        sys.exit(f"{args.test} did not meet its completion and report checks. See {logfile}")
    print(f"PASS {args.test} seed {args.seed}")


if __name__ == "__main__":
    main()
