## How it works

A linear feedback shift register makes cheap pseudo-random bits: here 10 flip-flops and one XOR, clocked once per
pixel. It looks like noise, but its period is only 1023 pixels while a line is 800, so every line is the line above
shifted by 223 pixels: the 'randomness' shows up as diagonal structure. Free running, the pattern drifts because
420000 clocks per frame is not a multiple of 1023. One switch reseeds every frame to freeze it.

All of this fits in a Tiny Tapeout **micro tile** (86.40 x 68.04 µm on IHP sg13cmos5l), running at the
real 25.175 MHz VGA pixel clock. There is no frame buffer: every pixel is computed as the beam passes.

## How to test

Connect the [TinyVGA PMOD](https://github.com/mole99/tiny-vga) to the output pins and a VGA monitor
(640x480 @ 60 Hz). Set the clock to 25.175 MHz and release reset. With all inputs at 0 you see the default effect;
the inputs change it while it runs:

| Input | Effect |
|---|---|
| `ui_in[0]` | Pause the LFSR |
| `ui_in[1]` | — |
| `ui_in[2]` | Reseed every frame |
| `ui_in[3]` | — |
| `ui_in[4]` | — |
| `ui_in[5]` | — |
| `ui_in[6]` | — |
| `ui_in[7]` | Sparse |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d11-lfsr)

## External hardware

TinyVGA PMOD on the output pins.
