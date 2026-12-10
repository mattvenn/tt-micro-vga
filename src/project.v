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
  // ui_in[0] freezes it, ui_in[1] runs it 4x faster.
  reg [6:0] t;
  wire frame_tick = (pix_y == 10'd480) && (pix_x == 10'd0);
  always @(posedge clk) begin
    if (!rst_n) t <= 0;
    else if (frame_tick && !ui_in[0]) t <= t + (ui_in[1] ? 7'd4 : 7'd1);
  end


  wire [9:0] ax = pix_x - 10'd320;
  wire [9:0] ay = pix_y - 10'd240;
  wire [8:0] dx = ax[9] ? ~ax[8:0] : ax[8:0];
  wire [8:0] dy = ay[9] ? ~ay[8:0] : ay[8:0];
  wire xbig = dx > dy;
  wire [8:0] mx = xbig ? dx : dy;
  wire [8:0] mn = xbig ? dy : dx;
  wire [8:0] d = ui_in[2] ? mx + {2'b0, mn[8:2]} : mx;
  // cheap log2: leading one position plus the next bit
  reg [3:0] e; reg m;
  always @(*) begin
    casez (d)
      9'b1????????: begin e = 4'd8; m = d[7]; end
      9'b01???????: begin e = 4'd7; m = d[6]; end
      9'b001??????: begin e = 4'd6; m = d[5]; end
      9'b0001?????: begin e = 4'd5; m = d[4]; end
      9'b00001????: begin e = 4'd4; m = d[3]; end
      9'b000001???: begin e = 4'd3; m = d[2]; end
      9'b0000001??: begin e = 4'd2; m = d[1]; end
      9'b00000001?: begin e = 4'd1; m = d[0]; end
      default:      begin e = 4'd0; m = 1'b0; end
    endcase
  end
  wire [4:0] z = {e, m} + {1'b0, t[6:3]};
  wire [2:0] oct = {ax[9], ay[9], xbig} + (ui_in[3] ? 3'd0 : t[5:3]);
  wire check = ui_in[7] ? z[0] : z[0] ^ oct[0];
  wire [1:0] shade = e[3:2] == 0 ? 2'd1 : (e[3] ? 2'd3 : 2'd2);
  wire [5:0] rgb = check ? {shade, shade & {1'b1, z[1]}, oct[2:1]} : {2'd0, oct[2] ? shade : 2'd0, shade[1], 1'b0};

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

  wire _unused = &{ui_in, pix_x, pix_y, t, mn, z, 1'b0};
endmodule
