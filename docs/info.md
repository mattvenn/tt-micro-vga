## How it works

Demoscene tunnels map each pixel to depth (1/distance) and angle (atan2), both too big for a micro tile. Here
depth comes from the position of the leading one bit in the distance from the centre, plus the next bit: a cheap
logarithm, which looks a lot like perspective. The angle is the octant: the signs of dx and dy and which is bigger. The
checkerboard of depth and octant, both shifted by the frame counter, flies towards you and spins.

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
| `ui_in[2]` | Square / octagon distance |
| `ui_in[3]` | No spin |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | Rings only |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d13-tunnel)

## External hardware

TinyVGA PMOD on the output pins.
