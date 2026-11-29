#!/usr/bin/env python3
# DESCRIPTION: Verilator: Verilog Test driver/expect definition
# SPDX-FileCopyrightText: 2026 Wilson Snyder
# SPDX-License-Identifier: LGPL-3.0-only OR Artistic-2.0

import vltest_bootstrap

test.scenarios('vlt')
if not test.have_solver:
    test.skip("No constraint solver installed")
test.compile(verilator_flags2=['--binary'])
test.execute()
test.passes()
