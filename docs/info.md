## How it works

Each scanline has at most one star. Its x position is a hash of the line number (a few XORs of the y bits)
plus the frame counter, shifted left by a layer number taken from the low bits of y, so different
layers scroll at 1x, 2x, 4x and 8x speed and the near stars are brighter. A star is drawn where the beam's x
matches. There is no memory: the whole starfield is recomputed on the fly every line. The mode switches change direction and
star density.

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
| `ui_in[2]` | Reverse |
| `ui_in[3]` | Dense |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | Coloured stars |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d12-stars)

## External hardware

TinyVGA PMOD on the output pins.
