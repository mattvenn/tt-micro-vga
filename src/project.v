/*
 * 10 PRINT Maze
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_maze (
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
  reg [3:0] t;
  wire frame_tick = (pix_y == 10'd480) && (pix_x == 10'd0);
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) t <= 0;
    else if (frame_tick && !ui_in[0]) t <= t + 4'd1;
  end


  wire [4:0] tx = pix_x[9:5];
  wire [3:0] ty = pix_y[8:5];
  wire [4:0] lx = pix_x[4:0];
  wire [4:0] ly = pix_y[4:0];
  wire [3:0] hx = tx[3:0] ^ {ty[1:0], ty[3:2]} ^ t;
  wire h = (hx[0] & ty[0]) ^ (hx[1] | tx[4]) ^ (hx[2] & hx[3]) ^ (ty[1] & tx[0]) ^ (ty[3] | hx[3]);
  wire [4:0] dd = lx + (h ? ~ly : ly);
  wire on = (dd[4:2] == 3'd0) || (dd[4:2] == 3'd7);
  wire [5:0] rgb = on ? 6'b011111 : {4'd0, 1'b0, ui_in[7]};

  wire [5:0] out = video_active ? rgb : 6'd0;

  // TinyVGA PMOD: {hsync, B0, G0, R0, vsync, B1, G1, R1}, rgb = {R[1:0], G[1:0], B[1:0]}
  assign uo_out = {hsync, out[0], out[2], out[4], vsync, out[1], out[3], out[5]};

  wire _unused = &{ui_in, pix_x, pix_y, t, dd, 1'b0};
endmodule
