## How it works

True circles need x squared plus y squared, and a multiplier is far too big for a micro tile. Instead the design
measures distance from the centre four cheap ways: the octagon approximation max + min/2 (a decent circle),
the diamond |dx| + |dy|, the square max(|dx|, |dy|) and the cross min(|dx|, |dy|). The ring colour is
the distance plus the frame counter, so the rings flow outwards.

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
| `ui_in[2]` | Metric bit 0 (octagon / diamond / square / cross) |
| `ui_in[3]` | Metric bit 1 |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | Reverse direction |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d03-rings)

## External hardware

TinyVGA PMOD on the output pins.
