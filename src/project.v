/*
 * Bouncing Box
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_bounce (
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

  // Frame counter: ticks once per frame, at the start of the bottom border.
  // ui_in[0] freezes it.
  reg [6:0] t;
  wire frame_tick = (pix_y == 10'd480) && (pix_x == 10'd0);
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) t <= 0;
    else if (frame_tick && !ui_in[0]) t <= t + 7'd1;
  end


  // no direction flip-flops: x and y are triangle waves of one counter
  wire [5:0] bx = t[6] ? ~t[5:0] : t[5:0];   // 8-pixel units, 0..63
  wire [4:0] by = t[5] ? ~t[4:0] : t[4:0];   // 12-ish pixel units via y/16, 0..31
  wire [5:0] rx = pix_x[8:3] - bx;
  wire [4:0] ry = pix_y[8:4] - by;
  wire in_box = (rx[5:3] == 3'd0) && (ry[4:2] == 3'd0);
  // the colour changes on every bounce, because t[6] and t[5] flip exactly when x and y turn round
  wire [1:0] col = t[6:5];
  wire logo = rx[2] ^ ry[1] ^ ui_in[2];
  wire [5:0] rgb = in_box ? (logo ? {col[1], 1'b1, col[0], 1'b1, ~col[1], 1'b1} : 6'b010101) : 6'd0;

  wire [5:0] out = video_active ? rgb : 6'd0;

  // TinyVGA PMOD: {hsync, B0, G0, R0, vsync, B1, G1, R1}, rgb = {R[1:0], G[1:0], B[1:0]}
  assign uo_out = {hsync, out[0], out[2], out[4], vsync, out[1], out[3], out[5]};

  wire _unused = &{ui_in, pix_x, pix_y, t, rx, ry, 1'b0};
endmodule
