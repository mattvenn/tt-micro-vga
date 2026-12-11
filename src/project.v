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


  // 10-bit LFSR, x^10 + x^7 + 1: period 1023, clocked by the pixel clock
  reg [9:0] lfsr;
  wire fb = lfsr[9] ^ lfsr[6];
  wire reseed = ui_in[2] && (pix_y == 10'd0) && (pix_x == 10'd0);
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) lfsr <= 10'h1;
    else if (reseed) lfsr <= 10'h1;
    else if (!ui_in[0]) lfsr <= {lfsr[8:0], fb};
  end
  wire [5:0] rgb = ui_in[7] ? {6{lfsr[5:0] == 6'h3F}} : lfsr[5:0];

  wire [5:0] out = video_active ? rgb : 6'd0;

  // TinyVGA PMOD: {hsync, B0, G0, R0, vsync, B1, G1, R1}, rgb = {R[1:0], G[1:0], B[1:0]}
  assign uo_out = {hsync, out[0], out[2], out[4], vsync, out[1], out[3], out[5]};

  wire _unused = &{ui_in, pix_x, pix_y, 1'b0};
endmodule
