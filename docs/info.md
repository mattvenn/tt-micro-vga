## How it works

Unlike the other effects this one needs real state: an x and y position, two direction bits and a colour,
about 20 flip-flops, which is a lot for a micro tile. The position moves in 4-pixel steps once per frame and reverses at the
edges; each bounce changes the colour. Inside the box an XOR pattern of the box-relative coordinates stands in for a logo.
Will it hit the corner?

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
| `ui_in[2]` | Big box |
| `ui_in[3]` | Hollow |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | Trails (no background) |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d14-bounce)

## External hardware

TinyVGA PMOD on the output pins.
