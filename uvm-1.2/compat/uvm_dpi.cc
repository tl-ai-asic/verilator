// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: Apache-2.0

// Use the UVM 1.2 DPI sources with Verilator's HDL backdoor implementation.
#ifdef __clang__
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#endif
#include <cstdlib>

extern "C" {
#include "uvm_dpi.h"
#include "uvm_common.c"
#include "uvm_regex.cc"
#include "uvm_hdl_verilator.c"
#include "uvm_svcmd_dpi.c"
}
#ifdef __clang__
#pragma clang diagnostic pop
#endif
