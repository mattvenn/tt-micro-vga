/*
 * Temporal Dither
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_flicker (
    input  wire [7:0] ui_in,   // switches, see docs/info.md
    output wire [7:0] uo_out,  // TinyVGA PMOD
    input  wire       clk,     // 25.175 MHz pixel clock
    input  wire       rst_n
);
  wire hsync, vsync, video_active;
  wire [9:0] pix_x, pix_y;

  hvsync_generator hvsync_gen (
      .clk(clk), .reset(~rst_n), .hsync(hsync), .vsync(vsync),
      .display_on(video_active), .hpos(pix_x), .vpos(pix_y)
  );


  // one bit that toggles every frame
  reg odd;
  always @(posedge clk) begin
    if (!rst_n) odd <= 0;
    else if (pix_y == 10'd480 && pix_x == 10'd0 && !ui_in[0]) odd <= ~odd;
  end
  wire [3:0] cr = pix_x[9:6];
  wire [3:0] cg = pix_y[8:5];
  wire [3:0] cb = pix_x[8:5] ^ pix_y[8:5];
  wire sp = (ui_in[3:2] == 2'd0) || (ui_in[3:2] == 2'd1);
  wire tm = (ui_in[3:2] == 2'd0) || (ui_in[3:2] == 2'd2);
  // 2-bit threshold: spatial checker in the top bit, frame parity in the bottom bit
  wire [1:0] thr = {sp & (pix_x[0] ^ pix_y[0] ^ (tm & odd)), tm & ~sp & odd};
  wire [1:0] qr = cr[3:2] + {1'b0, (cr[1:0] > thr) && (cr[3:2] != 2'd3)};
  wire [1:0] qg = cg[3:2] + {1'b0, (cg[1:0] > thr) && (cg[3:2] != 2'd3)};
  wire [1:0] qb = cb[3:2] + {1'b0, (cb[1:0] > thr) && (cb[3:2] != 2'd3)};
  wire [5:0] rgb = {qr, qg, qb};

  // Palette (ui_in[5:4]): 0 = as designed, 1 = grey from green, 2 = rotate channels, 3 = invert
  reg [5:0] pal;
  always @(*) begin
    case (ui_in[5:4])
      2'd0: pal = rgb;
      2'd1: pal = {{rgb[3:2], rgb[3:2], rgb[3:2]}};
      2'd2: pal = {{rgb[3:0], rgb[5:4]}};
      default: pal = ~rgb;
    endcase
  end
  wire [5:0] out = video_active ? pal : 6'd0;

  // TinyVGA PMOD: {hsync, B0, G0, R0, vsync, B1, G1, R1}, rgb = {R[1:0], G[1:0], B[1:0]}
  assign uo_out = {hsync, out[0], out[2], out[4], vsync, out[1], out[3], out[5]};

  wire _unused = &{ui_in, pix_x, pix_y, 1'b0};
endmodule
