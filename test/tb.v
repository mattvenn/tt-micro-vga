`default_nettype none
`timescale 1ns / 1ps

// Micro tile testbench: micro tiles only have ui_in, uo_out, clk and rst_n
module tb ();
  initial begin
`ifdef DUMP
    $dumpfile("tb.fst");
    $dumpvars(0, tb);
`endif
    #1;
  end

  reg clk;
  reg rst_n;
  reg [7:0] ui_in;
  wire [7:0] uo_out;

  `TOP_MODULE user_project (
      .ui_in (ui_in),
      .uo_out(uo_out),
      .clk   (clk),
      .rst_n (rst_n)
  );

  // TinyVGA PMOD decode
  wire hsync = uo_out[7];
  wire vsync = uo_out[3];
  wire [1:0] R = {uo_out[0], uo_out[4]};
  wire [1:0] G = {uo_out[1], uo_out[5]};
  wire [1:0] B = {uo_out[2], uo_out[6]};
endmodule
