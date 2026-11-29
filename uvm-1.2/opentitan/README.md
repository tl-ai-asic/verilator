<!--
SPDX-FileCopyrightText: 2026 Tao Liu
SPDX-License-Identifier: Apache-2.0
-->

# OpenTitan IP UVM smoke tests

These cases use OpenTitan's FuseSoC simulation cores and the Accellera UVM 1.2 library in this repository. Each case runs a named DVSim smoke sequence at one seed. The runner requires the sequence to finish, the OpenTitan pass banner, and zero UVM warnings, errors, and fatals.

Build this Verilator checkout, install Z3, and activate an OpenTitan Python environment with FuseSoC and the dependencies required by the core generators. The tested OpenTitan revision is `b4651b3`. For a fresh checkout at that revision, apply the shared interface corrections once. They remove explicit lifetimes from three method prototypes and handle a time-zero clock activation event.

```sh
git -C "$OPENTITAN" apply "$PWD/uvm-1.2/opentitan/common-interfaces.patch"
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" pattgen_smoke
```

Run from the Verilator checkout. Use `--help` for the supported cases and seed, wall-time limit, build-directory, and parallel build options. The default output directory is `$OPENTITAN/build/verilator-uvm/<ip>`. It contains the FuseSoC file list, compiled model, and build and simulation logs.

The upstream `cheriot_mem_sys_smoke_vseq` has an empty sequence body. Its pass checks that UVM starts, completes its phases, and exits cleanly. It provides no memory-transaction coverage.

I3C inherits the CSR reset and read/write smoke tests from OpenTitan's common CSR configuration. These use the register model for checking and set `+en_scb=0` as specified by DVSim. The I3C testplan currently lists no sequences for its controller and target traffic smoke testpoints.

The SoC debug controller runs the inherited CSR smoke cases. Its IP-specific `soc_dbg_ctrl_smoke_vseq` reports an unconditional placeholder UVM error. The checked-in sequence needs stimulus before that case can pass.

The mailbox DOE interrupt-message sequence checks 1,024 address and data pairs
sent from the SoC interface to the RoT interface. The mailbox CSR reset and
read/write cases also pass. The separate request and response smoke
(`mbx_smoke_vseq`) has a seed-1 scoreboard mismatch in the RDATA window.

```sh
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" mbx_doe_intr_msg
```

The USB device smoke sends a SETUP request, transfers data over the USB pins, and checks the device responses against the scoreboard's reference model.

The DMA handshake and generic smokes each run eight transfers at seed 1 with
the upstream scoreboard enabled. The runner uses `CC` (default `cc`) to compile
the C reference model from the FuseSoC file list. The separate memory smoke
currently fails when a SoC control-bus transfer crosses the 32-bit address
boundary. The scoreboard expects the address to continue above 4 GiB.

The SPI host smoke checks bidirectional traffic using the upstream scoreboard.
The SPI device flash smoke runs with either of OpenTitan's SRAM implementations.
Before running either IP at the pinned revision, apply the SPI array casts. IEEE
1800-2017 sections 7.6 and 6.22.2 require equivalent element types for these
whole unpacked-array assignments. The explicit casts convert between the
two-state and four-state byte element types used by the SPI agent.

```sh
git -C "$OPENTITAN" apply "$PWD/uvm-1.2/opentitan/spi-array-casts.patch"
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" spi_host_smoke
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" spi_device_flash_mode_1r1w
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" spi_device_flash_mode_2p
```

The I2C host smoke runs mixed read and write transactions with the scoreboard
enabled. Apply the I2C corrections at the pinned OpenTitan revision. Two
covergroup sample inputs share names with the built-in `start` and `stop`
methods. A target-mode sequence also passes a string as an assertion scope.
The patch renames the inputs and resolves the same assertion in module scope
when that sequence requests it.

```sh
git -C "$OPENTITAN" apply "$PWD/uvm-1.2/opentitan/i2c-coverage-and-assertion.patch"
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" i2c_host_smoke
```

The TL-UL smoke runs the Earl Grey peripheral crossbar's upstream host and
device sequences with the transaction scoreboard enabled.

```sh
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" tlul_xbar_peri_smoke
```

The entropy-source smoke uses the upstream `entropy_src_smoke_test` and reads
one seed through the entropy-data register at seed 1. The scoreboard checks
the transfer. Apply the coverage-bin correction at the pinned OpenTitan
revision. IEEE 1800-2017 section 19.5 prohibits a coverage-bin function from
reading a nonconstant variable outside its local scope. The patch declares the
existing bin resolution as a parameter with the same value.

```sh
git -C "$OPENTITAN" apply "$PWD/uvm-1.2/opentitan/entropy-src-covergroup-constant.patch"
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" entropy_src_smoke
```

The HMAC smoke uses the upstream scoreboard and C digest reference. Apply the
DPI correction at the pinned OpenTitan revision. IEEE 1800 Annex H.12.4 leaves
packed-element storage implementation-dependent. The patch reads the bytes
through the canonical packed-bit accessor defined in H.12.5.

```sh
git -C "$OPENTITAN" apply "$PWD/uvm-1.2/opentitan/hmac-dpi-packed-elements.patch"
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" hmac_smoke
```

The SRAM retention smoke checks memory accesses after reset and SRAM
initialization. It uses the upstream test class, sequence, assertions and
scoreboard. The runner adds read-only VPI visibility for the scoreboard and
selects the sequence includes for this build in its output directory. The
three omitted sequences are outside the retention smoke and require
assertion-control syntax or indexed randomization unavailable in this flow.

```sh
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" sram_ctrl_ret_smoke
```

The CSRNG smoke uses the upstream smoke test, scoreboard and C reference model.
Install OpenSSL's libcrypto development files and pkg-config. The runner
selects the sequence includes for this build in its output directory and
exposes the arbitration index to the scoreboard through read-only VPI.

```sh
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" csrng_smoke
```

The RRAM controller smoke runs the upstream region setup and a burst of software
operations covering 100 words. The testbench initializes its behavioral memory
through VPI. The simulation uses the RRAM configuration's bind top, `rram_ctrl_bind`.

    python3 uvm-1.2/opentitan/run.py --opentitan ../opentitan rram_ctrl_smoke

The KMAC smoke runs ten hashes at seed 1 using the upstream unmasked build mode,
its matching runtime configuration and the DPI digest scoreboard. Two sequences
outside the smoke use simulator-specific assertion-control operands and are
omitted from its generated sequence list.

Apply the KMAC patch to the tested OpenTitan checkout. The coverage bind uses the
local parameter forwarded to the child because a parameter expression cannot
contain a hierarchical reference (IEEE 1800-2023 6.20.2). The DPI functions use
`inout` for the caller-allocated digest buffer. A dynamic array actual cannot be
passed to an `output` open-array DPI formal (7.7).

```sh
git -C "$OPENTITAN" apply "$PWD/uvm-1.2/opentitan/kmac-bind-and-dpi.patch"
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" kmac_smoke
```

The AES smoke uses the upstream unmasked configuration, the `aes_smoke_test`
class and its `aes_stress_vseq` sequence. Its scoreboard compares messages
with the OpenSSL DPI reference model. Install OpenSSL and pkg-config before
running it. The DPI patch gives the caller-allocated dynamic byte array an
`inout` formal as required by IEEE 1800-2023 7.7.

The unmodified FuseSoC export includes error-test interfaces that pass quoted
strings to assertion-control tasks. IEEE 1800-2023 20.12 requires hierarchical
identifiers. For this nominal test the runner compiles copies with a fatal
diagnostic at those statements. A pass requires the smoke to complete without
executing any of them, with the design assertions and scoreboard enabled.

```sh
git -C "$OPENTITAN" apply "$PWD/uvm-1.2/opentitan/aes-dpi-open-array.patch"
python3 uvm-1.2/opentitan/run.py --opentitan "$OPENTITAN" aes_smoke
```
