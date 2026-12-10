## How it works

Interference patterns come from overlaying two sets of rings. Each set is made of diamonds,
|dx| + |dy| from its own centre, and the two centres orbit on triangle waves of the frame counter. Taking one bit
of each distance and XORing them makes moire fringes that sweep around the screen as the centres move.
The mode switches choose which distance bits interfere.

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
| `ui_in[2]` | Ring size bit 0 |
| `ui_in[3]` | Ring size bit 1 |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | Show only one source |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d10-moire)

## External hardware

TinyVGA PMOD on the output pins.
