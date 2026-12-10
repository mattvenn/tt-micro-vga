/*
 * Moire Interference
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_moire (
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


  wire [7:0] X = pix_x[9:2];
  wire [7:0] Y = {1'b0, pix_y[9:3]};
  wire [5:0] tr = t[6] ? ~t[5:0] : t[5:0];
  wire [6:0] t2 = t + 7'd40;
  wire [5:0] tq = t2[6] ? ~t2[5:0] : t2[5:0];
  wire [7:0] c1x = 8'd40 + {2'd0, tr};
  wire [7:0] c2x = 8'd120 - {2'd0, tq};
  wire [7:0] c2y = 8'd14 + {3'd0, tr[5:1]};
  wire [7:0] ex = X - c1x;
  wire [7:0] fx = X - c2x;
  wire [7:0] ey = Y - 8'd30;
  wire [7:0] fy = Y - c2y;
  wire [6:0] d1 = (ex[7] ? ~ex[6:0] : ex[6:0]) + (ey[7] ? ~ey[6:0] : ey[6:0]);
  wire [6:0] d2 = (fx[7] ? ~fx[6:0] : fx[6:0]) + (fy[7] ? ~fy[6:0] : fy[6:0]);
  reg a, b;
  always @(*) begin
    case (ui_in[3:2])
      2'd0: begin a = d1[2]; b = d2[2]; end
      2'd1: begin a = d1[1]; b = d2[1]; end
      2'd2: begin a = d1[3]; b = d2[3]; end
      default: begin a = d1[2]; b = d2[3]; end
    endcase
  end
  wire f = a ^ (b & ~ui_in[7]);
  wire [5:0] rgb = {f, a, f, b, ~f, 1'b0};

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

  wire _unused = &{ui_in, pix_x, pix_y, t, d1, d2, 1'b0};
endmodule
