/*
 * Parallax Starfield
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_stars (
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
  reg [7:0] t;
  wire frame_tick = (pix_y == 10'd480) && (pix_x == 10'd0);
  always @(posedge clk) begin
    if (!rst_n) t <= 0;
    else if (frame_tick && !ui_in[0]) t <= t + (ui_in[1] ? 8'd4 : 8'd1);
  end


  wire [1:0] layer = pix_y[1:0];
  wire [9:0] h = {pix_y[2] ^ pix_y[7], pix_y[5] ^ pix_y[3], pix_y[8] ^ pix_y[2], pix_y[4] ^ pix_y[9],
                  pix_y[6] ^ pix_y[3], pix_y[3], pix_y[7] ^ pix_y[5], pix_y[2] ^ pix_y[8], pix_y[4], pix_y[6]};
  reg [9:0] off;
  always @(*) begin
    case (layer)
      2'd0: off = {2'd0, t};
      2'd1: off = {1'd0, t, 1'b0};
      2'd2: off = {t, 2'b0};
      default: off = {t[6:0], 3'b0};
    endcase
  end
  wire [9:0] sx = ui_in[2] ? h - off : h + off;
  wire line_has_star = ui_in[3] || (pix_y[3:2] == {pix_y[6], pix_y[8]});
  wire star = line_has_star && (sx[9:2] == pix_x[9:2]);
  wire [1:0] br = layer;
  wire [5:0] rgb = star ? (ui_in[7] ? {h[1:0] | br, br, h[3:2] | br} : {br, br, br}) : 6'd0;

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

  wire _unused = &{ui_in, pix_x, pix_y, t, sx, 1'b0};
endmodule
