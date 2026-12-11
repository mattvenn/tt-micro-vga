/*
 * Breathing Checkerboard
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_checker (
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


  wire [9:0] ax = pix_x - 10'd320;
  wire [9:0] ay = pix_y - 10'd240;
  wire [3:0] tw = t[4] ? ~t[3:0] : t[3:0];
  reg c, c2;
  always @(*) begin
    case (tw[3:2])
      2'd0: begin c = ax[3] ^ ay[3]; c2 = ax[4] ^ ay[4]; end
      2'd1: begin c = ax[4] ^ ay[4]; c2 = ax[5] ^ ay[5]; end
      2'd2: begin c = ax[5] ^ ay[5]; c2 = ax[6] ^ ay[6]; end
      default: begin c = ax[6] ^ ay[6]; c2 = ax[7] ^ ay[7]; end
    endcase
  end
  wire l2 = c2 & ~ui_in[7];
  wire [5:0] rgb = ui_in[2] ? {6{c}} : {c, c ^ l2, 1'b0, l2, ~c, 1'b1};

  wire [5:0] out = video_active ? rgb : 6'd0;

  // TinyVGA PMOD: {hsync, B0, G0, R0, vsync, B1, G1, R1}, rgb = {R[1:0], G[1:0], B[1:0]}
  assign uo_out = {hsync, out[0], out[2], out[4], vsync, out[1], out[3], out[5]};

  wire _unused = &{ui_in, pix_x, pix_y, t, ax, ay, tw, 1'b0};
endmodule
