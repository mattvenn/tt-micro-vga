## How it works

Plotting the pixels where x AND y is zero draws the Sierpinski triangle, because that is exactly Pascal's
triangle modulo 2. One AND gate per bit and a zero detector is all it takes. The x coordinate is offset by the frame
counter so the fractal scrolls, and its colour cycles. The mode switches change the rule, scroll vertically, or require
only every other bit to be zero, which gives a denser, carpet-like fractal.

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
| `ui_in[2]` | Rule bit 0 |
| `ui_in[3]` | Rule bit 1 |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | Show background |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d09-sierpinski)

## External hardware

TinyVGA PMOD on the output pins.
