## How it works

A linear feedback shift register makes cheap pseudo-random bits: 16 flip-flops and a few XORs.
Clocked once per pixel it fills the screen with noise. Because its period (65535) and the frame (420000 clocks)
are unrelated, free-running noise moves like TV snow. The mode switches reseed it at every frame (frozen noise),
at every line (where you can see that the 'random' sequence is just shifted between lines), or only step it during visible
pixels. Hidden structure in randomness, laid bare.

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
| `ui_in[2]` | Reseed bit 0 (free / frame / line / visible-only) |
| `ui_in[3]` | Reseed bit 1 |
| `ui_in[4]` | Palette bit 0 |
| `ui_in[5]` | Palette bit 1 |
| `ui_in[6]` | — |
| `ui_in[7]` | Sparse (stars) |

Try it in your browser: [VGA Playground](https://vga-playground.com/?repo=mattvenn/tt-micro-vga&ref=d11-lfsr)

## External hardware

TinyVGA PMOD on the output pins.
