`timescale 1ns / 1ps

module sync2 (
    input  logic clk,
    input  logic d,             // asynchronous input
    output logic q              // synchronized to clk, two cycles late
);
    logic m;
    always_ff @(posedge clk) begin
        m <= d;
        q <= m;
    end
endmodule
