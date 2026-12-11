/*
 * Rule 30 Racing the Beam
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_rule30 (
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


  // 8 cells of 64 pixels; the automaton steps every 32 lines as the beam goes down
  reg [7:0] s;
  wire [7:0] l = {s[0], s[7:1]};
  wire [7:0] r = {s[6:0], s[7]};
  wire [7:0] nxt = l ^ (s | r);   // Rule 30
  wire band_end = (pix_y[4:0] == 5'd31) && (pix_x == 10'd700);
  wire frame_start = (pix_y == 10'd524) && (pix_x == 10'd700);
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) s <= 8'h10;
    else if (frame_start) s <= ui_in;
    else if (band_end) s <= nxt;
  end
  wire cell_on = s[pix_x[8:6]];
  wire [5:0] rgb = pix_x[9] ? 6'b000001 : cell_on ? {2'b11, pix_y[8:7], 2'b01} : 6'd0;

  wire [5:0] out = video_active ? rgb : 6'd0;

  // TinyVGA PMOD: {hsync, B0, G0, R0, vsync, B1, G1, R1}, rgb = {R[1:0], G[1:0], B[1:0]}
  assign uo_out = {hsync, out[0], out[2], out[4], vsync, out[1], out[3], out[5]};

  wire _unused = &{ui_in, pix_x, pix_y, 1'b0};
endmodule
