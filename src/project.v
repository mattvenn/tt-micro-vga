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


  reg [7:0] bx;   // 4-pixel units, 0..159
  reg [6:0] by;   // 4-pixel units, 0..119
  reg dx, dy;
  reg [2:0] col;
  wire [7:0] w = ui_in[2] ? 8'd32 : 8'd16;
  wire frame_tick = (pix_y == 10'd480) && (pix_x == 10'd0);
  wire [7:0] step = ui_in[1] ? 8'd3 : 8'd1;
  wire [7:0] bx_end = bx + w + step;
  wire hit_r = dx && (bx_end >= 8'd160);
  wire hit_l = !dx && (bx < step);
  wire [7:0] by_end = {1'b0, by} + w + step;
  wire hit_b = dy && (by_end >= 8'd120);
  wire hit_t = !dy && ({1'b0, by} < step);
  always @(posedge clk) begin
    if (!rst_n) begin
      bx <= 8'd20; by <= 7'd10; dx <= 1; dy <= 1; col <= 3'd1;
    end else if (frame_tick && !ui_in[0]) begin
      if (hit_r || hit_l) dx <= ~dx; else bx <= dx ? bx + step : bx - step;
      if (hit_b || hit_t) dy <= ~dy; else by <= dy ? by + step[6:0] : by - step[6:0];
      if (hit_r || hit_l || hit_b || hit_t) col <= (col == 3'd7) ? 3'd1 : col + 3'd1;
    end
  end
  wire [7:0] rx = pix_x[9:2] - bx;
  wire [7:0] ry2 = pix_y[9:2] - {1'b0, by};
  wire in_box = (rx < w) && (ry2 < w);
  wire edge_ = (rx == 0) || (ry2 == 0) || (rx == w - 1) || (ry2 == w - 1);
  wire logo = ui_in[3] ? edge_ : (rx[3] ^ ry2[3]) | edge_;
  wire [5:0] rgb = (in_box && logo) ? {col[2], col[2], col[1], col[1], col[0], col[0]} :
                   (ui_in[7] ? 6'd0 : {4'd0, 2'd1});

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
