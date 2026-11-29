// DESCRIPTION: Verilator: VPI writes during an HDL time step
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

#include "vltstd/vpi_user.h"

#include <cstdlib>

extern "C" void deposit(const char* path, int value) {
    vpiHandle handle = vpi_handle_by_name(const_cast<char*>(path), nullptr);
    if (!handle) std::abort();
    s_vpi_value vpiValue{};
    vpiValue.format = vpiIntVal;
    vpiValue.value.integer = value;
    vpi_put_value(handle, &vpiValue, nullptr, vpiNoDelay);
    vpi_release_handle(handle);
}
