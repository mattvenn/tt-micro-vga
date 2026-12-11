/*
 * Bayer Dither
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_bayer (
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


  wire [4:0] cr = pix_x[9:5];
  wire [4:0] cg = pix_y[8:4];
  wire [4:0] cb = ~pix_x[9:5];
  // 4x4 Bayer threshold from interleaved x and y bits, no table needed
  wire [2:0] bay = {pix_x[0] ^ pix_y[0], pix_y[0], pix_x[1] ^ pix_y[1]};
  wire [2:0] thr = ui_in[6] ? 3'd0 : ui_in[2] ? {bay[2:1], 1'b0} : bay;
  wire [1:0] qr = cr[4:3] + {1'b0, (cr[2:0] > thr) && (cr[4:3] != 2'd3)};
  wire [1:0] qg = cg[4:3] + {1'b0, (cg[2:0] > thr) && (cg[4:3] != 2'd3)};
  wire [1:0] qb = cb[4:3] + {1'b0, (cb[2:0] > thr) && (cb[4:3] != 2'd3)};
  wire [5:0] rgb = {qr, qg, qb};

  wire [5:0] out = video_active ? rgb : 6'd0;

  // TinyVGA PMOD: {hsync, B0, G0, R0, vsync, B1, G1, R1}, rgb = {R[1:0], G[1:0], B[1:0]}
  assign uo_out = {hsync, out[0], out[2], out[4], vsync, out[1], out[3], out[5]};

  wire _unused = &{ui_in, pix_x, pix_y, 1'b0};
endmodule
