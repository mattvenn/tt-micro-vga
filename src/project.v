/*
 * Calibration: VGA sync generator only, micro tile.
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_cal (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire       clk,
    input  wire       rst_n
);
  wire hsync, vsync, video_active;
  wire [9:0] pix_x, pix_y;
  wire [1:0] R, G, B;

  hvsync_generator hvsync_gen (
      .clk(clk), .reset(~rst_n), .hsync(hsync), .vsync(vsync),
      .display_on(video_active), .hpos(pix_x), .vpos(pix_y)
  );

  // minimal pattern so the counters are not optimised away
  assign R = video_active ? {pix_x[6], pix_y[6]} : 2'b00;
  assign G = video_active ? {pix_x[7], pix_y[7]} : 2'b00;
  assign B = video_active ? {pix_x[8], pix_y[8]} : 2'b00;

  // TinyVGA PMOD
  assign uo_out = {hsync, B[0], G[0], R[0], vsync, B[1], G[1], R[1]};

  wire _unused = &{ui_in, pix_x[5:0], pix_x[9], pix_y[5:0], pix_y[9], 1'b0};
endmodule
