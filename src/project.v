/*
 * Breathing Checkerboard
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_checker (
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
  reg [6:0] t;
  wire frame_tick = (pix_y == 10'd480) && (pix_x == 10'd0);
  always @(posedge clk) begin
    if (!rst_n) t <= 0;
    else if (frame_tick && !ui_in[0]) t <= t + (ui_in[1] ? 7'd4 : 7'd1);
  end


  wire [9:0] ax = pix_x - 10'd320;
  wire [9:0] ay = pix_y - 10'd240;
  wire [5:0] tw = t[6] ? ~t[5:0] : t[5:0];
  wire [1:0] s = tw[5:4];
  reg c1, c2;
  always @(*) begin
    case (s)
      2'd0: begin c1 = ax[3] ^ ay[3]; c2 = ax[4] ^ ay[4]; end
      2'd1: begin c1 = ax[4] ^ ay[4]; c2 = ax[5] ^ ay[5]; end
      2'd2: begin c1 = ax[5] ^ ay[5]; c2 = ax[6] ^ ay[6]; end
      default: begin c1 = ax[6] ^ ay[6]; c2 = ax[7] ^ ay[7]; end
    endcase
  end
  wire [1:0] lvl = {c1, c2 & ~ui_in[7]};
  reg [5:0] rgb;
  always @(*) begin
    case (ui_in[3:2])
      2'd0: rgb = {lvl, 2'd0, ~lvl};
      2'd1: rgb = {lvl, lvl, lvl};
      2'd2: rgb = {2'd3, lvl, 2'd0};
      default: rgb = {~lvl, lvl, lvl[0], c1};
    endcase
  end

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

  wire _unused = &{ui_in, pix_x, pix_y, t, ax, ay, tw, 1'b0};
endmodule
