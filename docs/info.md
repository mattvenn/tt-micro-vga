## How it works

The famous Commodore 64 one-liner 10 PRINT CHR$(205.5+RND(1)); : GOTO 10 prints a random '/' or '\\' forever, and a
maze emerges. Here each 32-pixel tile's choice is a hash of its column, row and the frame counter, so the maze slowly
re-randomises. Inside a tile the beam draws a thick diagonal by testing whether x + y or x - y is near zero.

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
| `ui_in[2]` | — |
| `ui_in[3]` | — |
| `ui_in[4]` | — |
| `ui_in[5]` | — |
| `ui_in[6]` | — |
| `ui_in[7]` | Blue background |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d17-maze)

## External hardware

TinyVGA PMOD on the output pins.
