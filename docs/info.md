## How it works

Munching Squares was discovered on the MIT PDP-1 in 1962. Every pixel compares a bitwise function of its
coordinates against a frame counter; as the threshold rises, squares appear to 'munch' their way across the
screen in a self-similar pattern. The mode switches change the bitwise operator, giving four different families of fractal-ish
growth patterns.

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
| `ui_in[2]` | Operator bit 0 (XOR / AND / OR / ADD) |
| `ui_in[3]` | Operator bit 1 |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | Invert threshold |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d01-munch)

## External hardware

TinyVGA PMOD on the output pins.
