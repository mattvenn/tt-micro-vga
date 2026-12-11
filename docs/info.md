## How it works

The screensaver classic. A bouncing box normally needs an x position, a y position and two direction flip-flops,
too much for a micro tile. Here there is only the frame counter: x is a triangle wave of the counter, y a triangle
wave at twice the rate. Triangle waves bounce, and the bit that flips at each turnaround also sets the box colour, so it
changes colour on every bounce for free. And it does hit the corner, every 128 frames.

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
| `ui_in[2]` | Invert logo |
| `ui_in[3]` | — |
| `ui_in[4]` | — |
| `ui_in[5]` | — |
| `ui_in[6]` | — |
| `ui_in[7]` | — |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d14-bounce)

## External hardware

TinyVGA PMOD on the output pins.
