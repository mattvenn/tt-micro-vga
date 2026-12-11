# Tiny Tapeout micro tile VGA experiment: report

**Question:** how much VGA graphics can you fit in a Tiny Tapeout **micro tile**, the new 1/5-size tile, running at
the real 25.175 MHz pixel clock and driving the [TinyVGA PMOD](https://github.com/mole99/tiny-vga)?

**Answer, in short:** {n_pass} of {n} designs hardened with a green GDS run. The bare 640x480 sync generator alone uses
{cal_area} µm² of cells ({cal_util}% placement utilisation), and designs stop fitting at about 3,000 µm², so every effect
has to live in roughly 1,000 µm²: about 5 flip-flops of state plus a few dozen gates. Each hardening run (GDS + precheck + gate-level test) took at most {wall_max} minutes on GitHub
Actions (average {wall_avg} minutes), within the 10-15 minute budget.

## Setup

- **Process:** IHP sg13cmos5l (the open IHP shuttle). Micro tile = 86.40 x 68.04 µm; only `ui_in[7:0]`, `uo_out[7:0]`,
  `clk` and `rst_n` (no `uio`, so no audio).
- **Tools:** the standard Tiny Tapeout GDS action (`tt-gds-action@ttihp27a`, LibreLane 3.1.0rc1, tt-support-tools `main`
  with micro tile support).
- **Config:** Uri's micro tile VGA settings: `CLOCK_PERIOD` 39.722 ns (the real pixel clock), `MAX_FANOUT_CONSTRAINT` 20,
  `DESIGN_REPAIR_MAX_SLEW_PCT` 0 and `DESIGN_REPAIR_MAX_CAP_PCT` 0, plus three area savers found during the
  experiment (see *Lessons*): an asynchronous reset, `SYNTH_STRATEGY` "AREA 0", and `buf_4`/`buf_2` clock tree buffers.
- **Code:** every design uses the VGA Playground's `hvsync_generator` (changed to an asynchronous reset) and the
  TinyVGA pinout `uo_out = {{hsync, B0, G0, R0, vsync, B1, G1, R1}}`, so each one loads unchanged in the
  [VGA Playground](https://vga-playground.com). In most designs switch `ui_in[0]` freezes the animation; the
  switches change each effect while it runs (see each design's `docs/info.md`).
- **Branches:** one branch per design (`dNN-name`); `d00-cal` is the calibration (sync generator and a colour grid only).
- **Budget:** 20 designs, at most 3 hardening attempts each, CI jobs limited to 15 minutes.
