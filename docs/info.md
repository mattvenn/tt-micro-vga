## How it works

Pixel patterns built from coordinate bits are fragile in an interesting way: reverse a few bits and the picture
shatters into a different, still structured, image. Each of switches 2 to 7 replaces one bit of the y coordinate with
its mirror-image bit before it is XORed with x and the frame counter. All 64 combinations are different pictures.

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
| `ui_in[2]` | Glitch y bit 0 |
| `ui_in[3]` | Glitch y bit 1 |
| `ui_in[4]` | Glitch y bit 2 |
| `ui_in[5]` | Glitch y bit 3 |
| `ui_in[6]` | Glitch y bit 4 |
| `ui_in[7]` | Glitch y bit 5 |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d19-glitch)

## External hardware

TinyVGA PMOD on the output pins.
