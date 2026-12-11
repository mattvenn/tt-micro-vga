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
  // ui_in[0] freezes it.
  reg [4:0] t;
  wire frame_tick = (pix_y == 10'd480) && (pix_x == 10'd0);
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) t <= 0;
    else if (frame_tick && !ui_in[0]) t <= t + 5'd1;
  end


  // two sets of concentric squares, one centred, one sliding with the frame counter
  wire [5:0] ax = pix_x[9:4] - 6'd20;
  wire [5:0] bx = pix_x[9:4] - {1'b0, t};
  wire [5:0] ay = pix_y[9:4] - 6'd15;
  wire [4:0] dx1 = ax[5] ? ~ax[4:0] : ax[4:0];
  wire [4:0] dx2 = bx[5] ? ~bx[4:0] : bx[4:0];
  wire [4:0] dy  = ay[5] ? ~ay[4:0] : ay[4:0];
  wire r1 = (dx1 > dy) ? dx1[1] : dy[1];
  wire r2 = (dx2 > dy) ? dx2[1] : dy[1];
  wire f = r1 ^ r2;
  wire [5:0] rgb = ui_in[2] ? {6{f}} : {f, f, r1, f, r2, f};

  wire [5:0] out = video_active ? rgb : 6'd0;

  // TinyVGA PMOD: {hsync, B0, G0, R0, vsync, B1, G1, R1}, rgb = {R[1:0], G[1:0], B[1:0]}
  assign uo_out = {hsync, out[0], out[2], out[4], vsync, out[1], out[3], out[5]};

  wire _unused = &{ui_in, pix_x, pix_y, t, dx1, dx2, dy, 1'b0};
endmodule
