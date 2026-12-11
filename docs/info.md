## How it works

The checker colour is one bit of x XOR one bit of y, and choosing which bit sets the square size. So the zoom is
just a 4-way multiplexer driven by a triangle wave of the frame counter, and the board 'breathes' in and out from the
centre of the screen. A second checker at twice the size is mixed in to give extra tones.

All of this fits in a Tiny Tapeout **micro tile** (86.40 x 68.04 µm on IHP sg13cmos5l), running at the
real 25.175 MHz VGA pixel clock. There is no frame buffer: every pixel is computed as the beam passes.

## How to test

Connect the [TinyVGA PMOD](https://github.com/mole99/tiny-vga) to the output pins and a VGA monitor
(640x480 @ 60 Hz). Set the clock to 25.175 MHz and release reset. With all inputs at 0 you see the default effect;
the inputs change it while it runs:

| Input | Effect |
|---|---|
| `ui_in[0]` | Freeze |
| `ui_in[1]` | — |
| `ui_in[2]` | Black and white |
| `ui_in[3]` | — |
| `ui_in[4]` | — |
| `ui_in[5]` | — |
| `ui_in[6]` | — |
| `ui_in[7]` | Single layer |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d08-checker)

## External hardware

TinyVGA PMOD on the output pins.
