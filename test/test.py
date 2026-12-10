# SPDX-FileCopyrightText: © 2026 Matt Venn
# SPDX-License-Identifier: Apache-2.0
#
# Generic VGA checks for a micro tile design on the TinyVGA PMOD.
# Fast enough for gate level simulation: it waits on sync edges, not on every clock.

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge
from cocotb.utils import get_sim_time

PERIOD_NS = 40  # ~25 MHz pixel clock
H_TOTAL, H_SYNC = 800, 96
V_TOTAL, V_SYNC = 525, 2


async def reset(dut, ui=0, start_clock=True):
    if start_clock:
        cocotb.start_soon(Clock(dut.clk, PERIOD_NS, unit="ns").start())
    dut.ui_in.value = ui
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1


def cycles(t0, t1):
    return round((t1 - t0) / PERIOD_NS)


@cocotb.test()
async def test_hsync(dut):
    await reset(dut)
    await FallingEdge(dut.hsync)
    t0 = get_sim_time("ns")
    await RisingEdge(dut.hsync)
    t1 = get_sim_time("ns")
    await FallingEdge(dut.hsync)
    t2 = get_sim_time("ns")
    assert cycles(t0, t1) == H_SYNC, f"hsync pulse {cycles(t0, t1)}"
    assert cycles(t0, t2) == H_TOTAL, f"line period {cycles(t0, t2)}"
    # outputs must be black during the sync pulse
    await FallingEdge(dut.hsync)
    await ClockCycles(dut.clk, 10, rising=False)
    assert int(dut.R.value) == 0 and int(dut.G.value) == 0 and int(dut.B.value) == 0, "colour during hsync"


@cocotb.test()
async def test_vsync(dut):
    for i, ui in enumerate((0xFF,)):
        await reset(dut, ui, start_clock=(i == 0))
        await FallingEdge(dut.vsync)
        t0 = get_sim_time("ns")
        await RisingEdge(dut.vsync)
        t1 = get_sim_time("ns")
        await FallingEdge(dut.vsync)
        t2 = get_sim_time("ns")
        assert cycles(t0, t1) == V_SYNC * H_TOTAL, f"vsync pulse {cycles(t0, t1)} (ui_in={ui:#x})"
        assert cycles(t0, t2) == V_TOTAL * H_TOTAL, f"frame period {cycles(t0, t2)} (ui_in={ui:#x})"
