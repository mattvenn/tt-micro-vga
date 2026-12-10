## How it works

A pixel that alternates between two neighbouring levels on every frame looks like the level in between,
at 60 Hz your eye averages it. Combining that with a 2x2 spatial pattern that also swaps every frame turns 2 bits
per channel into an apparent 4. The screen is split into a smooth colour field; the mode switches show spatial only,
temporal only, both, or neither, for direct comparison.

All of this fits in a Tiny Tapeout **micro tile** (86.40 x 68.04 µm on IHP sg13cmos5l), running at the
real 25.175 MHz VGA pixel clock. There is no frame buffer: every pixel is computed as the beam passes.

## How to test

Connect the [TinyVGA PMOD](https://github.com/mole99/tiny-vga) to the output pins and a VGA monitor
(640x480 @ 60 Hz). Set the clock to 25.175 MHz and release reset. With all inputs at 0 you see the default effect;
the inputs change it while it runs:

| Input | Effect |
|---|---|
| `ui_in[0]` | Freeze (stops the flicker) |
| `ui_in[1]` | — |
| `ui_in[2]` | Mode bit 0 (both / spatial / temporal / none) |
| `ui_in[3]` | Mode bit 1 |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | — |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d07-flicker)

## External hardware

TinyVGA PMOD on the output pins.
