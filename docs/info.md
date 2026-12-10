## How it works

The XOR of the x and y coordinates makes a famous nested-squares texture used in countless
demos because it costs nothing to compute. Here x is offset by the frame counter so the texture scrolls, and the
mode switches choose which bits of (x XOR y), (x AND y) and the raw coordinates become the 2-bit red, green and blue.

All of this fits in a Tiny Tapeout **micro tile** (86.40 x 68.04 µm on IHP sg13cmos5l), running at the
real 25.175 MHz VGA pixel clock. There is no frame buffer: every pixel is computed as the beam passes.

## How to test

Connect the [TinyVGA PMOD](https://github.com/mole99/tiny-vga) to the output pins and a VGA monitor
(640x480 @ 60 Hz). Set the clock to 25.175 MHz and release reset. With all inputs at 0 you see the default effect;
the inputs change it while it runs:

| Input | Effect |
|---|---|
| `ui_in[0]` | Freeze |
| `ui_in[1]` | Speed x4 |
| `ui_in[2]` | Mapping bit 0 |
| `ui_in[3]` | Mapping bit 1 |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | — |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d02-xortex)

## External hardware

TinyVGA PMOD on the output pins.
