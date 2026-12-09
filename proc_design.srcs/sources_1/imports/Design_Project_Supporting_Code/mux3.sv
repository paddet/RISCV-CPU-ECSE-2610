`timescale 1ns / 1ps
// mux3.sv - four-input multiplexer. Provided not complete.
// s = 00 selects d0, 01 selects d1, 10 selects d2. The code 11 is not used.
module mux4 #(
    parameter int WIDTH = 32
) (
    input  logic [WIDTH-1:0] d0, d1, d2, d3,
    input  logic [1:0]       s,
    output logic [WIDTH-1:0] y
);
    
    always_comb
    case (s)
        2'b00:   y = d0;
        2'b01:   y = d1;
        2'b10:   y = d2;
        2'b11:   y = d3;
        default: y = 32'bx;
    endcase

endmodule

module mux3 #(
    parameter int WIDTH = 32
) (
    input  logic [WIDTH-1:0] d0, d1, d2,
    input  logic [1:0]       s,
    output logic [WIDTH-1:0] y
);
    
    always_comb
    case (s)
        2'b00:   y = d0;
        2'b01:   y = d1;
        2'b10:   y = d2;
        default: y = 32'bx;
    endcase

endmodule
