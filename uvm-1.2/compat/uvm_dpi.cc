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
// Accellera uses an empty expression to match every string. BSD regcomp rejects it.
static int uvm_regcomp(regex_t* compiled, const char* pattern, int flags) {
    return regcomp(compiled, *pattern ? pattern : "^", flags);
}
#define regcomp uvm_regcomp
#include "uvm_regex.cc"
#undef regcomp
#include "uvm_hdl_verilator.c"
#include "uvm_svcmd_dpi.c"
}
#ifdef __clang__
#pragma clang diagnostic pop
#endif
