## How it works

A one-dimensional cellular automaton usually needs memory to draw its history, one row per generation. Here there
is no memory, just 8 flip-flops holding the current row. The beam draws that row, and every 32 lines the automaton takes
one step of Rule 30, so the screen shows 15 generations as the beam draws them. The 8 switches set the first row each
frame: toggle them and watch the space-time diagram change.

All of this fits in a Tiny Tapeout **micro tile** (86.40 x 68.04 µm on IHP sg13cmos5l), running at the
real 25.175 MHz VGA pixel clock. There is no frame buffer: every pixel is computed as the beam passes.

## How to test

Connect the [TinyVGA PMOD](https://github.com/mole99/tiny-vga) to the output pins and a VGA monitor
(640x480 @ 60 Hz). Set the clock to 25.175 MHz and release reset. With all inputs at 0 you see the default effect;
the inputs change it while it runs:

| Input | Effect |
|---|---|
| `ui_in[0]` | Seed cell 0 |
| `ui_in[1]` | Seed cell 1 |
| `ui_in[2]` | Seed cell 2 |
| `ui_in[3]` | Seed cell 3 |
| `ui_in[4]` | Seed cell 4 |
| `ui_in[5]` | Seed cell 5 |
| `ui_in[6]` | Seed cell 6 |
| `ui_in[7]` | Seed cell 7 |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d18-rule30)

## External hardware

TinyVGA PMOD on the output pins.
