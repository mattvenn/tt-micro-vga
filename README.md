# Tiny Tapeout micro tile VGA experiment

Twenty small VGA animations, each squeezed into a Tiny Tapeout **micro tile** (86.40 x 68.04 µm on IHP sg13cmos5l)
and driving the [TinyVGA PMOD](https://github.com/mole99/tiny-vga) at the real 25.175 MHz pixel clock.

**➡ [Read the report](REPORT.md)**: every design with a frame, its switch modes, GDS status, a VGA Playground link and
its hardening numbers, plus what we learned about fitting VGA into a micro tile.

Each design lives on its own branch (`dNN-name`) as a complete Tiny Tapeout project; open any of them in the
[VGA Playground](https://vga-playground.com) with `?repo=mattvenn/tt-micro-vga&ref=<branch>`.
The `metrics` branch collects hardening numbers from each GDS run (see `.github/workflows/metrics.yaml`).
