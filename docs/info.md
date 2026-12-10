## How it works

Plasma effects add up a few sine waves of x, y and time. A sine table is too big for a micro tile, so this
uses triangle waves: a triangle wave is just a counter whose lower bits are inverted when its top bit is set.
Two waves, one moving with x and one with y in the opposite direction, are combined; the mode switches choose sum,
XOR, or either wave alone.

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
| `ui_in[2]` | Combine bit 0 (sum / XOR / x wave / y wave) |
| `ui_in[3]` | Combine bit 1 |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | — |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d04-plasma)

## External hardware

TinyVGA PMOD on the output pins.
