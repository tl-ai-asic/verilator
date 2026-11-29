#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Tao Liu
# SPDX-License-Identifier: Apache-2.0

"""Run the standard Accellera UVM 1.2 cases applicable to two-state Verilator."""

import re
import sys

from run import VHDL_BACKDOOR_EXAMPLES, main


EXCLUDED = {
    # Binary and hexadecimal formatting require preserved X/Z bits.
    '03data/90Mantis/4621',
    '70regs/90Mantis/4088',
    # These checks compare vendor-specific type names or class handles.
    '00basic/25typename',
    '10resources/99Mantis_fixes/3413_write_auditing',
    '10resources/99Mantis_fixes/3416',
    # VCS -ntb_opts check=all and vendor-specific simulator command lines.
    '00basic/90Mantis/4923',
    '50cmdlineproc/05get_args/00basic',
    '50cmdlineproc/10get_plusargs/00basic',
    *VHDL_BACKDOOR_EXAMPLES,
    # The checker assumes a particular traversal order for class keys (SV 7.8.3).
    '11tlm/20tlm2/10gp/20extfunc',
    '35objections/91heartbeat/04modes/03one_active',
    # A concurrent raise can cancel a pending UVM objection drain.
    '35objections/04callback/03hier',
    # A pending DUT nonblocking assignment can overwrite the test's backdoor deposit.
    '70regs/80examples/10oc_ethernet',
}


def is_applicable(case):
    # Accellera's admin/bin/run_tests descends only into [0-9][0-9]* directories.
    return case not in EXCLUDED and all(re.match(r'[0-9]{2}', part) for part in case.split('/'))


if __name__ == '__main__':
    sys.exit(main(case_filter=is_applicable))
