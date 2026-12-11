# Tiny Tapeout micro tile VGA experiment: report

**Question:** how much VGA graphics can you fit in a Tiny Tapeout **micro tile**, the new 1/5-size tile, running at
the real 25.175 MHz pixel clock and driving the [TinyVGA PMOD](https://github.com/mole99/tiny-vga)?

**Answer, in short:** 20 of 20 designs hardened with a green GDS run. The bare 640x480 sync generator alone uses
1885 µm² of cells (55.3% placement utilisation), and designs stop fitting at about 3,000 µm², so every effect
has to live in roughly 1,000 µm²: about 5 flip-flops of state plus a few dozen gates. Each hardening run (GDS + precheck + gate-level test) took at most 10.3 minutes on GitHub
Actions (average 7.4 minutes), within the 10-15 minute budget.

## Setup

- **Process:** IHP sg13cmos5l (the open IHP shuttle). Micro tile = 86.40 x 68.04 µm; only `ui_in[7:0]`, `uo_out[7:0]`,
  `clk` and `rst_n` (no `uio`, so no audio).
- **Tools:** the standard Tiny Tapeout GDS action (`tt-gds-action@ttihp27a`, LibreLane 3.1.0rc1, tt-support-tools `main`
  with micro tile support).
- **Config:** Uri's micro tile VGA settings: `CLOCK_PERIOD` 39.722 ns (the real pixel clock), `MAX_FANOUT_CONSTRAINT` 20,
  `DESIGN_REPAIR_MAX_SLEW_PCT` 0 and `DESIGN_REPAIR_MAX_CAP_PCT` 0, plus three area savers found during the
  experiment (see *Lessons*): an asynchronous reset, `SYNTH_STRATEGY` "AREA 0", and `buf_4`/`buf_2` clock tree buffers.
- **Code:** every design uses the VGA Playground's `hvsync_generator` (changed to an asynchronous reset) and the
  TinyVGA pinout `uo_out = {hsync, B0, G0, R0, vsync, B1, G1, R1}`, so each one loads unchanged in the
  [VGA Playground](https://vga-playground.com). In most designs switch `ui_in[0]` freezes the animation; the
  switches change each effect while it runs (see each design's `docs/info.md`).
- **Branches:** one branch per design (`dNN-name`); `d00-cal` is the calibration (sync generator and a colour grid only).
- **Budget:** 20 designs, at most 3 hardening attempts each, CI jobs limited to 15 minutes.


## Summary

| Design | GDS | Play | Synth area µm² | Util | Setup slack | Flops | Attempts | CI wall time |
|---|---|---|---:|---:|---:|---:|---:|---:|
| [VGA micro tile calibration](https://github.com/mattvenn/tt-micro-vga/tree/d00-cal) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d00-cal)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad00-cal) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d00-cal) | 1885 | 55.3% | 29.1 ns | 22 | 3 | 4.8 min |
| [Munching Squares](https://github.com/mattvenn/tt-micro-vga/tree/d01-munch) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d01-munch)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad01-munch) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d01-munch) | 2696 | 75.4% | 21.4 ns | 28 | 2 | 7.7 min |
| [XOR Texture](https://github.com/mattvenn/tt-micro-vga/tree/d02-xortex) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d02-xortex)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad02-xortex) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d02-xortex) | 2676 | 76.0% | 22.6 ns | 27 | 2 | 8.2 min |
| [Distance Rings](https://github.com/mattvenn/tt-micro-vga/tree/d03-rings) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d03-rings)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad03-rings) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d03-rings) | 2861 | 77.0% | 21.8 ns | 27 | 2 | 7.5 min |
| [Triangle Plasma](https://github.com/mattvenn/tt-micro-vga/tree/d04-plasma) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d04-plasma)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad04-plasma) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d04-plasma) | 2881 | 78.2% | 22.4 ns | 27 | 2 | 7.1 min |
| [Raster Bars](https://github.com/mattvenn/tt-micro-vga/tree/d05-bars) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d05-bars)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad05-bars) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d05-bars) | 2774 | 77.1% | 20.8 ns | 28 | 2 | 7.6 min |
| [Bayer Dither](https://github.com/mattvenn/tt-micro-vga/tree/d06-bayer) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d06-bayer)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad06-bayer) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d06-bayer) | 2114 | 60.6% | 22.2 ns | 22 | 2 | 8.9 min |
| [Temporal Dither](https://github.com/mattvenn/tt-micro-vga/tree/d07-flicker) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d07-flicker)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad07-flicker) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d07-flicker) | 2259 | 61.0% | 22.2 ns | 23 | 2 | 4.8 min |
| [Breathing Checkerboard](https://github.com/mattvenn/tt-micro-vga/tree/d08-checker) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d08-checker)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad08-checker) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d08-checker) | 2591 | 75.1% | 22.5 ns | 27 | 3 | 6.6 min |
| [Scrolling Sierpinski](https://github.com/mattvenn/tt-micro-vga/tree/d09-sierpinski) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d09-sierpinski)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad09-sierpinski) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d09-sierpinski) | 2658 | 74.7% | 22.9 ns | 27 | 2 | 6.6 min |
| [Moire Interference](https://github.com/mattvenn/tt-micro-vga/tree/d10-moire) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d10-moire)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad10-moire) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d10-moire) | 3050 | 81.3% | 22.9 ns | 27 | 2 | 9.8 min |
| [LFSR Noise](https://github.com/mattvenn/tt-micro-vga/tree/d11-lfsr) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d11-lfsr)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad11-lfsr) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d11-lfsr) | 2707 | 80.2% | 23.0 ns | 32 | 2 | 6.1 min |
| [Parallax Starfield](https://github.com/mattvenn/tt-micro-vga/tree/d12-stars) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d12-stars)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad12-stars) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d12-stars) | 3001 | 81.7% | 21.3 ns | 28 | 2 | 7.8 min |
| [Log Tunnel](https://github.com/mattvenn/tt-micro-vga/tree/d13-tunnel) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d13-tunnel)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad13-tunnel) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d13-tunnel) | 2722 | 72.8% | 22.3 ns | 25 | 2 | 7.0 min |
| [Bouncing Box](https://github.com/mattvenn/tt-micro-vga/tree/d14-bounce) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d14-bounce)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad14-bounce) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d14-bounce) | 3030 | 84.5% | 22.8 ns | 29 | 2 | 6.2 min |
| [Oscilloscope](https://github.com/mattvenn/tt-micro-vga/tree/d15-scope) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d15-scope)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad15-scope) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d15-scope) | 2863 | 77.4% | 22.0 ns | 28 | 1 | 8.4 min |
| [Binary vs Gray Code](https://github.com/mattvenn/tt-micro-vga/tree/d16-gray) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d16-gray)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad16-gray) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d16-gray) | 2573 | 72.7% | 28.3 ns | 28 | 1 | 8.6 min |
| [10 PRINT Maze](https://github.com/mattvenn/tt-micro-vga/tree/d17-maze) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d17-maze)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad17-maze) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d17-maze) | 2805 | 75.6% | 23.3 ns | 26 | 1 | 9.3 min |
| [Rule 30 Racing the Beam](https://github.com/mattvenn/tt-micro-vga/tree/d18-rule30) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d18-rule30)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad18-rule30) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d18-rule30) | 2854 | 81.9% | 28.8 ns | 30 | 1 | 10.3 min |
| [Glitch Keyboard](https://github.com/mattvenn/tt-micro-vga/tree/d19-glitch) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d19-glitch)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad19-glitch) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d19-glitch) | 2611 | 74.6% | 22.7 ns | 27 | 1 | 5.8 min |
| [Switchboard](https://github.com/mattvenn/tt-micro-vga/tree/d20-switch) | [![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d20-switch)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad20-switch) | [▶](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d20-switch) | 2591 | 71.4% | 22.0 ns | 22 | 2 | 6.6 min |

## The designs

### VGA micro tile calibration — `d00-cal`

Sync generator plus a colour test grid: measures how much of a micro tile is left for VGA effects

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d00-cal)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad00-cal) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d00-cal)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d00-cal) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d00-cal/docs/info.md)

<img src="report/d00-cal-frame.png" width="320">
*estimate 1914 µm² · synthesised 1885 µm² · utilisation 55.3% · setup slack 29.1 ns · hold slack 0.13 ns · 399 cells · 22 flip-flops · 3 hardening attempt(s) · CI 4.8 min (gds 3.4 min)*

### Munching Squares — `d01-munch`

The 1962 PDP-1 hack: pixels light up where (x XOR y) is below a rising threshold

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d01-munch)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad01-munch) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d01-munch)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d01-munch) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d01-munch/docs/info.md)

<img src="report/d01-munch-frame.png" width="320">
<img src="report/d01-munch-modes.png" width="640">

*estimate 2733 µm² · synthesised 2696 µm² · utilisation 75.4% · setup slack 21.4 ns · hold slack 0.13 ns · 434 cells · 28 flip-flops · 2 hardening attempt(s) · CI 7.7 min (gds 3.5 min)*

### XOR Texture — `d02-xortex`

The classic demoscene XOR texture, scrolling, with four ways of turning bits into colour

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d02-xortex)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad02-xortex) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d02-xortex)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d02-xortex) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d02-xortex/docs/info.md)

<img src="report/d02-xortex-frame.png" width="320">
<img src="report/d02-xortex-modes.png" width="640">

*estimate 2684 µm² · synthesised 2676 µm² · utilisation 76.0% · setup slack 22.6 ns · hold slack 0.15 ns · 428 cells · 27 flip-flops · 2 hardening attempt(s) · CI 8.2 min (gds 3.9 min)*

### Distance Rings — `d03-rings`

Concentric rings for four distance measures - octagon, diamond, square and cross - with no multiplier

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d03-rings)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad03-rings) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d03-rings)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d03-rings) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d03-rings/docs/info.md)

<img src="report/d03-rings-frame.png" width="320">
<img src="report/d03-rings-modes.png" width="640">

*estimate 2790 µm² · synthesised 2861 µm² · utilisation 77.0% · setup slack 21.8 ns · hold slack 0.13 ns · 432 cells · 27 flip-flops · 2 hardening attempt(s) · CI 7.5 min (gds 4.0 min)*

### Triangle Plasma — `d04-plasma`

A demoscene plasma built from triangle waves instead of sine tables

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d04-plasma)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad04-plasma) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d04-plasma)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d04-plasma) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d04-plasma/docs/info.md)

<img src="report/d04-plasma-frame.png" width="320">
<img src="report/d04-plasma-modes.png" width="640">

*estimate 2884 µm² · synthesised 2881 µm² · utilisation 78.2% · setup slack 22.4 ns · hold slack 0.15 ns · 431 cells · 27 flip-flops · 2 hardening attempt(s) · CI 7.1 min (gds 3.7 min)*

### Raster Bars — `d05-bars`

Copper-style red, green and blue bars bouncing through each other

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d05-bars)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad05-bars) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d05-bars)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d05-bars) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d05-bars/docs/info.md)

<img src="report/d05-bars-frame.png" width="320">
<img src="report/d05-bars-modes.png" width="640">

*estimate 2720 µm² · synthesised 2774 µm² · utilisation 77.1% · setup slack 20.8 ns · hold slack 0.13 ns · 404 cells · 28 flip-flops · 2 hardening attempt(s) · CI 7.6 min (gds 3.5 min)*

### Bayer Dither — `d06-bayer`

Ordered dithering squeezes smooth 5-bit gradients out of a 2-bit-per-channel DAC

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d06-bayer)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad06-bayer) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d06-bayer)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d06-bayer) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d06-bayer/docs/info.md)

<img src="report/d06-bayer-frame.png" width="320">
<img src="report/d06-bayer-modes.png" width="640">

*estimate 2289 µm² · synthesised 2114 µm² · utilisation 60.6% · setup slack 22.2 ns · hold slack 0.16 ns · 427 cells · 22 flip-flops · 2 hardening attempt(s) · CI 8.9 min (gds 4.1 min)*

### Temporal Dither — `d07-flicker`

Flickering between frames to show colours the 64-colour DAC cannot make

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d07-flicker)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad07-flicker) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d07-flicker)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d07-flicker) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d07-flicker/docs/info.md)

<img src="report/d07-flicker-frame.png" width="320">
<img src="report/d07-flicker-modes.png" width="640">

*estimate 2332 µm² · synthesised 2259 µm² · utilisation 61.0% · setup slack 22.2 ns · hold slack 0.15 ns · 448 cells · 23 flip-flops · 2 hardening attempt(s) · CI 4.8 min (gds 3.2 min)*

### Breathing Checkerboard — `d08-checker`

A checkerboard that zooms in and out from the centre, with a second scale layered on top

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d08-checker)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad08-checker) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d08-checker)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d08-checker) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d08-checker/docs/info.md)

<img src="report/d08-checker-frame.png" width="320">
<img src="report/d08-checker-modes.png" width="640">

*estimate 2628 µm² · synthesised 2591 µm² · utilisation 75.1% · setup slack 22.5 ns · hold slack 0.18 ns · 420 cells · 27 flip-flops · 3 hardening attempt(s) · CI 6.6 min (gds 3.3 min)*

### Scrolling Sierpinski — `d09-sierpinski`

Sierpinski triangles from (x AND y) == 0, scrolling and recolouring

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d09-sierpinski)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad09-sierpinski) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d09-sierpinski)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d09-sierpinski) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d09-sierpinski/docs/info.md)

<img src="report/d09-sierpinski-frame.png" width="320">
<img src="report/d09-sierpinski-modes.png" width="640">

*estimate 2659 µm² · synthesised 2658 µm² · utilisation 74.7% · setup slack 22.9 ns · hold slack 0.14 ns · 430 cells · 27 flip-flops · 2 hardening attempt(s) · CI 6.6 min (gds 2.9 min)*

### Moire Interference — `d10-moire`

Two moving sets of diamond ripples XORed together make shifting moire fringes

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d10-moire)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad10-moire) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d10-moire)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d10-moire) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d10-moire/docs/info.md)

<img src="report/d10-moire-frame.png" width="320">
<img src="report/d10-moire-modes.png" width="640">

*estimate 3015 µm² · synthesised 3050 µm² · utilisation 81.3% · setup slack 22.9 ns · hold slack 0.15 ns · 428 cells · 27 flip-flops · 2 hardening attempt(s) · CI 9.8 min (gds 6.5 min)*

### LFSR Noise — `d11-lfsr`

A 16-bit LFSR clocked by the pixel clock: TV snow, frozen noise, and the hidden structure of pseudo-randomness

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d11-lfsr)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad11-lfsr) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d11-lfsr)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d11-lfsr) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d11-lfsr/docs/info.md)

<img src="report/d11-lfsr-frame.png" width="320">
<img src="report/d11-lfsr-modes.png" width="640">

*estimate 2666 µm² · synthesised 2707 µm² · utilisation 80.2% · setup slack 23.0 ns · hold slack 0.13 ns · 401 cells · 32 flip-flops · 2 hardening attempt(s) · CI 6.1 min (gds 3.3 min)*

### Parallax Starfield — `d12-stars`

Four layers of stars scrolling at different speeds, placed by a hash of the line number

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d12-stars)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad12-stars) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d12-stars)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d12-stars) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d12-stars/docs/info.md)

<img src="report/d12-stars-frame.png" width="320">
<img src="report/d12-stars-modes.png" width="640">

*estimate 2920 µm² · synthesised 3001 µm² · utilisation 81.7% · setup slack 21.3 ns · hold slack 0.15 ns · 413 cells · 28 flip-flops · 2 hardening attempt(s) · CI 7.8 min (gds 4.0 min)*

### Log Tunnel — `d13-tunnel`

A rotating checkerboard tunnel with no division: depth from a leading-one detector

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d13-tunnel)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad13-tunnel) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d13-tunnel)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d13-tunnel) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d13-tunnel/docs/info.md)

<img src="report/d13-tunnel-frame.png" width="320">
<img src="report/d13-tunnel-modes.png" width="640">

*estimate 2704 µm² · synthesised 2722 µm² · utilisation 72.8% · setup slack 22.3 ns · hold slack 0.12 ns · 441 cells · 25 flip-flops · 2 hardening attempt(s) · CI 7.0 min (gds 3.9 min)*

### Bouncing Box — `d14-bounce`

The screensaver classic: a box that bounces off the edges and changes colour every time it hits one

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d14-bounce)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad14-bounce) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d14-bounce)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d14-bounce) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d14-bounce/docs/info.md)

<img src="report/d14-bounce-frame.png" width="320">
<img src="report/d14-bounce-modes.png" width="640">

*estimate 2988 µm² · synthesised 3030 µm² · utilisation 84.5% · setup slack 22.8 ns · hold slack 0.13 ns · 413 cells · 29 flip-flops · 2 hardening attempt(s) · CI 6.2 min (gds 4.6 min)*

### Oscilloscope — `d15-scope`

Two waveforms traced like an oscilloscope - triangle, sawtooth, square and their sum - with no frame buffer

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d15-scope)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad15-scope) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d15-scope)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d15-scope) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d15-scope/docs/info.md)

<img src="report/d15-scope-frame.png" width="320">
<img src="report/d15-scope-modes.png" width="640">

*estimate 2820 µm² · synthesised 2863 µm² · utilisation 77.4% · setup slack 22.0 ns · hold slack 0.16 ns · 436 cells · 28 flip-flops · 1 hardening attempt(s) · CI 8.4 min (gds 5.4 min)*

### Binary vs Gray Code — `d16-gray`

A 10-bit frame counter shown as big bars in binary and Gray code, to see why only one Gray bit changes at a time

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d16-gray)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad16-gray) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d16-gray)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d16-gray) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d16-gray/docs/info.md)

<img src="report/d16-gray-frame.png" width="320">
<img src="report/d16-gray-modes.png" width="640">

*estimate 2602 µm² · synthesised 2573 µm² · utilisation 72.7% · setup slack 28.3 ns · hold slack 0.16 ns · 420 cells · 28 flip-flops · 1 hardening attempt(s) · CI 8.6 min (gds 3.7 min)*

### 10 PRINT Maze — `d17-maze`

The Commodore 64 one-liner 10 PRINT CHR$(205.5+RND(1)); : GOTO 10, as a hashed Truchet maze that slowly mutates

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d17-maze)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad17-maze) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d17-maze)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d17-maze) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d17-maze/docs/info.md)

<img src="report/d17-maze-frame.png" width="320">
<img src="report/d17-maze-modes.png" width="640">

*estimate 2647 µm² · synthesised 2805 µm² · utilisation 75.6% · setup slack 23.3 ns · hold slack 0.12 ns · 438 cells · 26 flip-flops · 1 hardening attempt(s) · CI 9.3 min (gds 6.0 min)*

### Rule 30 Racing the Beam — `d18-rule30`

A 16-cell cellular automaton that steps as the beam moves down the screen, drawing its own space-time diagram

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d18-rule30)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad18-rule30) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d18-rule30)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d18-rule30) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d18-rule30/docs/info.md)

<img src="report/d18-rule30-frame.png" width="320">
<img src="report/d18-rule30-modes.png" width="640">

*estimate 2737 µm² · synthesised 2854 µm² · utilisation 81.9% · setup slack 28.8 ns · hold slack 0.12 ns · 382 cells · 30 flip-flops · 1 hardening attempt(s) · CI 10.3 min (gds 7.8 min)*

### Glitch Keyboard — `d19-glitch`

Six switches rewire which bits of the y coordinate feed an XOR pattern: a keyboard for glitch art

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d19-glitch)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad19-glitch) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d19-glitch)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d19-glitch) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d19-glitch/docs/info.md)

<img src="report/d19-glitch-frame.png" width="320">
<img src="report/d19-glitch-modes.png" width="640">

*estimate 2571 µm² · synthesised 2611 µm² · utilisation 74.6% · setup slack 22.7 ns · hold slack 0.16 ns · 416 cells · 27 flip-flops · 1 hardening attempt(s) · CI 5.8 min (gds 4.4 min)*

### Switchboard — `d20-switch`

No animation and no state beyond the sync generator: the 8 switches are the picture. The smallest design in the set

[![gds](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml/badge.svg?branch=d20-switch)](https://github.com/mattvenn/tt-micro-vga/actions/workflows/gds.yaml?query=branch%3Ad20-switch) · **[▶ Open in the VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d20-switch)** · [source](https://github.com/mattvenn/tt-micro-vga/tree/d20-switch) · [how it works and what the switches do](https://github.com/mattvenn/tt-micro-vga/tree/d20-switch/docs/info.md)

<img src="report/d20-switch-frame.png" width="320">
<img src="report/d20-switch-modes.png" width="640">

*estimate 2582 µm² · synthesised 2591 µm² · utilisation 71.4% · setup slack 22.0 ns · hold slack 0.17 ns · 474 cells · 22 flip-flops · 2 hardening attempt(s) · CI 6.6 min (gds 3.5 min)*


## Lessons

### 1. The micro tile budget, measured

| | Synth area (µm²) | Utilisation | Result |
|---|---:|---:|---|
| Micro tile die (86.40 x 68.04 µm) | 5,879 die | | |
| `d00-cal`: sync generator + colour grid, async reset, area synthesis | 1,885 | 55% | pass |
| Largest designs that passed (`d10-moire`, `d12-stars`, `d14-bounce`, `d18-rule30`) | 2,850 – 3,050 | 81 – 85% | pass |
| `d20-switch` attempt 1 (sync reset, delay synthesis, big clock buffers) | 3,240 | ~92% after hold fixing | **fail**: hold buffers could not be legalised (DPL-0033) |
| First versions of most designs | 4,000 – 7,900 | | **fail**: did not fit at all |

So a micro tile holds about **3,000 µm² of synthesised cells** before placement breaks, and the bare 640x480
sync generator takes **~1,900 µm²** of that. On IHP sg13cmos5l a flip-flop (`dfrbpq_1`) is 49 µm²; the sync generator's
22 flip-flops alone are 1,078 µm². **Every effect has ~1,000 µm²: roughly a 5-bit frame counter plus 40–60 gates.**
A 4x4 bouncing box with real position registers, a 16-cell automaton or a 10-bit counter do not fit; the original
designs were 2-3x too big.

### 2. Three free area savings (worth adding to the micro tile template)

1. **Asynchronous reset.** The IHP flip-flop has a reset pin. With the playground's synchronous reset, every
   flip-flop also gets a tie-high cell and reset gating logic; switching `hvsync_generator` to
   `always @(posedge clk or posedge reset)` removed 22-38 tie cells per design.
2. **`SYNTH_STRATEGY: "AREA 0"`.** LibreLane's default is `"DELAY 4"`. At 25 MHz there are ~21-29 ns of setup slack, so
   optimising for delay is wasted area. Together with (1) this cut the calibration design from 2,324 to 1,885 µm² (-19%)
   and `d20-switch` from 3,240 to 2,591 µm², turning a failure into a pass at 71%.
3. **Small clock tree buffers.** CTS put five `buf_16` cells (~45 µm² each) on a 22-sink clock;
   `CTS_ROOT_BUFFER: sg13cmos5l_buf_4` and `CTS_CLK_BUFFERS: [buf_4, buf_2]` are plenty at 25 MHz.

Uri's settings (real 39.722 ns pixel clock, fanout 20, no slew/cap repair margin) all held: every design closed timing
with 20+ ns of setup slack and no slew, cap or fanout violations.

### 3. Design tricks that fit

- **Make one counter do everything.** `d14-bounce` has no position or direction registers: x and y are triangle waves
  of the frame counter, and the counter bit that flips at each turn-round also sets the colour.
- **Prefer XOR and AND to adders.** Most designs that fit combine coordinate bits with XOR/AND; an 8-bit adder costs about as much as
  the rest of the effect.
- **Fake the expensive maths:** max(|dx|,|dy|) instead of a radius, a leading-one detector instead of 1/z (`d13-tunnel`),
  triangle waves instead of sine tables (`d04-plasma`, `d05-bars`).
- **Use the switches as state.** `d18-rule30` takes its seed row from `ui_in` instead of spending flip-flops on it;
  `d19-glitch` and `d20-switch` turn the switches into the picture's parameters. A switch that only feeds a mux or an XOR
  costs a handful of gates.
- **What did not survive the budget:** the 4-way palette switch on every design (~200 µm²), 4x speed, octagonal
  distance, two-wave sums, the gamepad decoder (its shift register alone needs about as many flip-flops as the sync generator).

### 4. CI and workflow

- **Time:** hardening a micro tile is quick; most of the run is tool setup and precheck. All runs stayed inside the
  15-minute job limit. One early run hung in routing with no limit (GitHub's default job timeout is 6 hours), so the design
  branches now set `timeout-minutes: 15`, plus a per-branch concurrency group so a new push cancels the old run.
- **Local hardening** could not run in this environment: LibreLane's PDK download (`ciel`) is redirected to a host the
  sandbox does not allow. Instead, a local Yosys generic-gate estimate, calibrated against two real GitHub runs
  (≈ 49 µm² per flip-flop, ≈ 5 µm² per NAND2-equivalent), predicted synthesised area to within 6% for every design (within 3% for most), which was enough
  to decide what to push.
- **Pages:** the template's `viewer` job deploys GitHub Pages, which only works on the default branch; it was removed from
  the design branches so their GDS status reflects hardening only.
- **VGA Playground:** micro tile designs (no `uio`, no `ena`) load and run unchanged with `?repo=…&ref=<branch>`; the
  playground already detects designs without `uio` (no audio). All 21 branches were loaded from GitHub into a local
  build of the playground (vga-playground.com itself was not reachable from the build sandbox): every one compiled
  and ran with no error, at 39-58 FPS.

<img src="report/playground-d13-tunnel.png" width="700">

### 5. Ideas not tried

- Unregistered sync outputs (saves 2 flip-flops but may glitch).
- A shared sync generator in the micro tile container: four VGA micro tiles each pay ~1,900 µm² for identical counters.
- A 320x240 mode (pixel doubling does not shrink the counters, but it would halve the useful bits).
