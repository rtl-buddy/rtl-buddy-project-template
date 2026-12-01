# SPDX-FileCopyrightText: © 2025 Project Template Contributors
# SPDX-License-Identifier: Apache-2.0
"""The wafer.space example chip's counter test, through its pads.

From wafer.space's gf180mcu project template (cocotb/chip_top_tb.py). The same
test runs on the RTL and on the routed netlist; the netlist has supply ports,
which the test powers.
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer

SUPPLIES = {"VDD": 1, "VSS": 0, "DVDD": 1, "DVSS": 0}


def _power(dut):
    for name, value in SUPPLIES.items():
        try:
            getattr(dut, name).value = value
        except AttributeError:
            pass


async def _start_up(dut):
    dut.input_PAD.value = 0
    _power(dut)
    cocotb.start_soon(Clock(dut.clk_PAD, 20, "ns").start())
    dut.rst_n_PAD.value = 0
    await Timer(1000, "ns")
    dut.rst_n_PAD.value = 1


@cocotb.test()
async def test_counter(dut):
    """With every input high the counter counts; after 100 cycles the bidir pads read 99."""
    await _start_up(dut)
    await ClockCycles(dut.clk_PAD, 10)

    dut.input_PAD.value = (1 << len(dut.input_PAD)) - 1
    await ClockCycles(dut.clk_PAD, 100)

    assert dut.bidir_PAD.value == 100 - 1
