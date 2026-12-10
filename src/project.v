/*
 * Raster Bars
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_bars (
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


  wire [6:0] pos = ui_in[2] ? pix_x[8:2] : pix_y[8:2];
  wire [7:0] tr = t;
  wire [7:0] tg = t + 8'd85;
  wire [7:0] tb = {t[6:0], 1'b0};
  wire [6:0] pr = tr[7] ? ~tr[6:0] : tr[6:0];
  wire [6:0] pg = tg[7] ? ~tg[6:0] : tg[6:0];
  wire [6:0] pb = tb[7] ? ~tb[6:0] : tb[6:0];
  wire [6:0] dr = pos - pr;
  wire [6:0] dg = pos - pg;
  wire [6:0] db = pos - pb;
  // each bar is 16 units tall; brightness is a triangle across it
  wire [1:0] ir = dr[3] ? ~dr[2:1] : dr[2:1];
  wire [1:0] ig = dg[3] ? ~dg[2:1] : dg[2:1];
  wire [1:0] ib = db[3] ? ~db[2:1] : db[2:1];
  wire [1:0] h = {2{ui_in[3]}};
  wire [5:0] rgb = {dr[6:4] == 0 ? ir ^ h : 2'd0,
                    dg[6:4] == 0 ? ig ^ h : 2'd0,
                    db[6:4] == 0 ? ib ^ h : 2'd0};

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

  wire _unused = &{ui_in, pix_x, pix_y, t, dr, dg, db, 1'b0};
endmodule
