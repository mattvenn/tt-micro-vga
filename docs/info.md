## How it works

The TinyVGA PMOD only has 2 bits per colour channel: 64 colours. Ordered (Bayer) dithering adds a fixed
threshold pattern before rounding, trading resolution for apparent colour depth. Each channel here is a 5-bit gradient,
and the Bayer matrix is built from bit-interleaving x and y, with no table. The switches compare 4x4, 2x2 and no dithering,
so you can watch the banding appear and disappear.

All of this fits in a Tiny Tapeout **micro tile** (86.40 x 68.04 µm on IHP sg13cmos5l), running at the
real 25.175 MHz VGA pixel clock. There is no frame buffer: every pixel is computed as the beam passes.

## How to test

Connect the [TinyVGA PMOD](https://github.com/mole99/tiny-vga) to the output pins and a VGA monitor
(640x480 @ 60 Hz). Set the clock to 25.175 MHz and release reset. With all inputs at 0 you see the default effect;
the inputs change it while it runs:

| Input | Effect |
|---|---|
| `ui_in[0]` | — |
| `ui_in[1]` | — |
| `ui_in[2]` | Use 2x2 matrix |
| `ui_in[3]` | — |
| `ui_in[4]` | — |
| `ui_in[5]` | — |
| `ui_in[6]` | Dither off |
| `ui_in[7]` | — |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d06-bayer)

## External hardware

TinyVGA PMOD on the output pins.
