## How it works

This is the floor of the experiment: nothing but the sync generator and a little combinational logic. The six
low switches are a mask applied to the x and y coordinate bits, and the two high switches choose how they are combined
(XOR, AND, add, or a mix). With 256 switch settings it is a pocket pattern generator, and its area shows how much of a
micro tile the VGA timing alone costs.

All of this fits in a Tiny Tapeout **micro tile** (86.40 x 68.04 µm on IHP sg13cmos5l), running at the
real 25.175 MHz VGA pixel clock. There is no frame buffer: every pixel is computed as the beam passes.

## How to test

Connect the [TinyVGA PMOD](https://github.com/mole99/tiny-vga) to the output pins and a VGA monitor
(640x480 @ 60 Hz). Set the clock to 25.175 MHz and release reset. With all inputs at 0 you see the default effect;
the inputs change it while it runs:

| Input | Effect |
|---|---|
| `ui_in[0]` | Mask bit 0 |
| `ui_in[1]` | Mask bit 1 |
| `ui_in[2]` | Mask bit 2 |
| `ui_in[3]` | Mask bit 3 |
| `ui_in[4]` | Mask bit 4 |
| `ui_in[5]` | Mask bit 5 |
| `ui_in[6]` | Operator bit 0 |
| `ui_in[7]` | Operator bit 1 |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d20-switch)

## External hardware

TinyVGA PMOD on the output pins.
