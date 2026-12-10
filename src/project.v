/*
 * Distance Rings
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_rings (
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
  // ui_in[0] freezes it, ui_in[1] runs it 4x faster.
  reg [5:0] t;
  wire frame_tick = (pix_y == 10'd480) && (pix_x == 10'd0);
  always @(posedge clk) begin
    if (!rst_n) t <= 0;
    else if (frame_tick && !ui_in[0]) t <= t + (ui_in[1] ? 6'd4 : 6'd1);
  end


  wire [9:0] ax = pix_x - 10'd320;
  wire [9:0] ay = pix_y - 10'd240;
  wire [8:0] dx = ax[9] ? ~ax[8:0] : ax[8:0];
  wire [8:0] dy = ay[9] ? ~ay[8:0] : ay[8:0];
  wire       xbig = dx > dy;
  wire [8:0] mx = xbig ? dx : dy;
  wire [8:0] mn = xbig ? dy : dx;
  reg  [8:0] d;
  always @(*) begin
    case (ui_in[3:2])
      2'd0: d = mx + {1'b0, mn[8:1]};
      2'd1: d = dx + dy;
      2'd2: d = mx;
      default: d = mn;
    endcase
  end
  wire [2:0] ring = d[6:4] + (ui_in[7] ? t[5:3] : ~t[5:3]);
  wire [5:0] rgb = {ring[2:1], ring[1:0], ring[0], d[3]};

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

  wire _unused = &{ui_in, pix_x, pix_y, t, d, 1'b0};
endmodule
