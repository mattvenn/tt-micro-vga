
## Lessons

### 1. The micro tile budget, measured

| | Synth area (µm²) | Utilisation | Result |
|---|---:|---:|---|
| Micro tile die (86.40 x 68.04 µm) | 5,879 die | | |
| `d00-cal`: sync generator + colour grid, async reset, area synthesis | 1,885 | 55% | pass |
| Largest designs that passed (`d10-moire`, `d12-stars`, `d14-bounce`, `d18-rule30`) | 2,850 – 3,050 | 81 – 85% | pass |
| `d20-switch` attempt 1 (sync reset, delay synthesis, big clock buffers) | 3,240 | ~92% after hold fixing | **fail**: hold buffers could not be legalised (DPL-0033) |
| First versions of most designs | 4,000 – 7,900 | | **fail**: did not fit at all |

So a micro tile holds about **3,000 µm² of synthesised cells** before placement breaks, and the bare 640x480
sync generator takes **~1,900 µm²** of that. On IHP sg13cmos5l a flip-flop (`dfrbpq_1`) is 49 µm²; the sync generator's
22 flip-flops alone are 1,078 µm². **Every effect has ~1,000 µm²: roughly a 5-bit frame counter plus 40–60 gates.**
A 4x4 bouncing box with real position registers, a 16-cell automaton or a 10-bit counter do not fit; the original
designs were 2-3x too big.

### 2. Three free area savings (worth adding to the micro tile template)

1. **Asynchronous reset.** The IHP flip-flop has a reset pin. With the playground's synchronous reset, every
   flip-flop also gets a tie-high cell and reset gating logic; switching `hvsync_generator` to
   `always @(posedge clk or posedge reset)` removed 22-38 tie cells per design.
2. **`SYNTH_STRATEGY: "AREA 0"`.** LibreLane's default is `"DELAY 4"`. At 25 MHz there are ~21-29 ns of setup slack, so
   optimising for delay is wasted area. Together with (1) this cut the calibration design from 2,324 to 1,885 µm² (-19%)
   and `d20-switch` from 3,240 to 2,591 µm², turning a failure into a pass at 71%.
3. **Small clock tree buffers.** CTS put five `buf_16` cells (~45 µm² each) on a 22-sink clock;
   `CTS_ROOT_BUFFER: sg13cmos5l_buf_4` and `CTS_CLK_BUFFERS: [buf_4, buf_2]` are plenty at 25 MHz.

Uri's settings (real 39.722 ns pixel clock, fanout 20, no slew/cap repair margin) all held: every design closed timing
with 20+ ns of setup slack and no slew, cap or fanout violations.

### 3. Design tricks that fit

- **Make one counter do everything.** `d14-bounce` has no position or direction registers: x and y are triangle waves
  of the frame counter, and the counter bit that flips at each turn-round also sets the colour.
- **Prefer XOR and AND to adders.** Most designs that fit combine coordinate bits with XOR/AND; an 8-bit adder costs about as much as
  the rest of the effect.
- **Fake the expensive maths:** max(|dx|,|dy|) instead of a radius, a leading-one detector instead of 1/z (`d13-tunnel`),
  triangle waves instead of sine tables (`d04-plasma`, `d05-bars`).
- **Use the switches as state.** `d18-rule30` takes its seed row from `ui_in` instead of spending flip-flops on it;
  `d19-glitch` and `d20-switch` turn the switches into the picture's parameters. A switch that only feeds a mux or an XOR
  costs a handful of gates.
- **What did not survive the budget:** the 4-way palette switch on every design (~200 µm²), 4x speed, octagonal
  distance, two-wave sums, the gamepad decoder (its shift register alone needs about as many flip-flops as the sync generator).

### 4. CI and workflow

- **Time:** hardening a micro tile is quick; most of the run is tool setup and precheck. All runs stayed inside the
  15-minute job limit. One early run hung in routing with no limit (GitHub's default job timeout is 6 hours), so the design
  branches now set `timeout-minutes: 15`, plus a per-branch concurrency group so a new push cancels the old run.
- **Local hardening** could not run in this environment: LibreLane's PDK download (`ciel`) is redirected to a host the
  sandbox does not allow. Instead, a local Yosys generic-gate estimate, calibrated against two real GitHub runs
  (≈ 49 µm² per flip-flop, ≈ 5 µm² per NAND2-equivalent), predicted synthesised area to within 6% for every design (within 3% for most), which was enough
  to decide what to push.
- **Pages:** the template's `viewer` job deploys GitHub Pages, which only works on the default branch; it was removed from
  the design branches so their GDS status reflects hardening only.
- **VGA Playground:** micro tile designs (no `uio`, no `ena`) load and run unchanged with `?repo=…&ref=<branch>`; the
  playground already detects designs without `uio` (no audio). All 21 branches were loaded from GitHub into a local
  build of the playground (vga-playground.com itself was not reachable from the build sandbox): every one compiled
  and ran with no error, at 39-58 FPS.

<img src="report/playground-d13-tunnel.png" width="700">

### 5. Ideas not tried

- Unregistered sync outputs (saves 2 flip-flops but may glitch).
- A shared sync generator in the micro tile container: four VGA micro tiles each pay ~1,900 µm² for identical counters.
- A 320x240 mode (pixel doubling does not shrink the counters, but it would halve the useful bits).
