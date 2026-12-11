/*
 * Binary vs Gray Code
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_gray (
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
  reg [5:0] t;
  wire frame_tick = (pix_y == 10'd480) && (pix_x == 10'd0);
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) t <= 0;
    else if (frame_tick && !ui_in[0]) t <= t + 6'd1;
  end


  wire [5:0] gray = t ^ {1'b0, t[5:1]};
  wire [2:0] col = 3'd5 - pix_x[8:6];
  wire bottom = pix_y[8];
  wire [5:0] word = bottom ? gray : t;
  wire bit_ = word[col];
  wire valid = (pix_x[8:6] < 3'd6) && !pix_x[9];
  wire border = (pix_x[5:3] == 3'd0) || (pix_y[7:4] == 4'hF);
  wire [5:0] rgb = (!valid || border) ? 6'd0 : bit_ ? (bottom ? 6'b001111 : 6'b111100) : 6'b000001;

  wire [5:0] out = video_active ? rgb : 6'd0;

  // TinyVGA PMOD: {hsync, B0, G0, R0, vsync, B1, G1, R1}, rgb = {R[1:0], G[1:0], B[1:0]}
  assign uo_out = {hsync, out[0], out[2], out[4], vsync, out[1], out[3], out[5]};

  wire _unused = &{ui_in, pix_x, pix_y, t, 1'b0};
endmodule
