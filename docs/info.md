## How it works

Demoscene tunnels map each pixel to depth (1/distance) and angle (atan2), both too big for a micro tile. Here
the depth is the position of the leading one bit of the distance from the centre, a cheap logarithm that looks a lot like
perspective, and the angle is the octant (the signs of dx and dy and which is bigger). Their checkerboard, with the depth
shifted by the frame counter, flies towards you.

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
| `ui_in[2]` | Rings only |
| `ui_in[3]` | — |
| `ui_in[4]` | — |
| `ui_in[5]` | — |
| `ui_in[6]` | — |
| `ui_in[7]` | — |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d13-tunnel)

## External hardware

TinyVGA PMOD on the output pins.
