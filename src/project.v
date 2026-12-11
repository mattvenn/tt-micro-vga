/*
 * Log Tunnel
 * Tiny Tapeout micro tile VGA experiment - https://github.com/mattvenn/tt-micro-vga
 * SPDX-FileCopyrightText: 2026 Matt Venn
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module tt_um_mattvenn_vga_tunnel (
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


  wire [6:0] ax = pix_x[9:3] - 7'd40;
  wire [5:0] ay = pix_y[8:3] - 6'd30;
  wire [5:0] dx = ax[6] ? ~ax[5:0] : ax[5:0];
  wire [4:0] dy = ay[5] ? ~ay[4:0] : ay[4:0];
  wire xbig = dx > {1'b0, dy};
  wire [5:0] d = xbig ? dx : {1'b0, dy};
  // cheap log2 of the distance: position of the leading one
  reg [2:0] e;
  always @(*) begin
    casez (d)
      6'b1?????: e = 3'd5;
      6'b01????: e = 3'd4;
      6'b001???: e = 3'd3;
      6'b0001??: e = 3'd2;
      6'b00001?: e = 3'd1;
      default:   e = 3'd0;
    endcase
  end
  wire [2:0] z = e + t[4:2];
  wire chk = z[0] ^ (ui_in[2] ? 1'b0 : (ax[6] ^ ay[5] ^ xbig));
  wire [5:0] rgb = chk ? {e[2:1], 2'b11, e[2:1]} : {2'b00, e[1:0], 2'b01};

  wire [5:0] out = video_active ? rgb : 6'd0;

  // TinyVGA PMOD: {hsync, B0, G0, R0, vsync, B1, G1, R1}, rgb = {R[1:0], G[1:0], B[1:0]}
  assign uo_out = {hsync, out[0], out[2], out[4], vsync, out[1], out[3], out[5]};

  wire _unused = &{ui_in, pix_x, pix_y, t, ax, ay, z, 1'b0};
endmodule
