/*
 * LFSR Noise
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_lfsr (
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


  reg [15:0] lfsr;
  wire fb = lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10];
  wire start_frame = (pix_y == 10'd0) && (pix_x == 10'd0);
  wire start_line = (pix_x == 10'd0);
  reg reseed;
  always @(*) begin
    case (ui_in[3:2])
      2'd1: reseed = start_frame;
      2'd2: reseed = start_line;
      default: reseed = 1'b0;
    endcase
  end
  wire step = !ui_in[0] && (ui_in[3:2] != 2'd3 || video_active);
  always @(posedge clk) begin
    if (!rst_n || reseed) lfsr <= 16'hACE1;
    else if (step) lfsr <= {lfsr[14:0], fb};
  end
  wire sparse_on = lfsr[7:0] == 8'hFF;
  wire [5:0] rgb = ui_in[7] ? {6{sparse_on}} : lfsr[5:0];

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
