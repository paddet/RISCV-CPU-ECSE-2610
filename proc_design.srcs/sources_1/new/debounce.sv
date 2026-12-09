`timescale 1ns / 1ps


module debounce #(
    parameter int STABLE = 1_000_000        // 10 ms at 100 MHz
) (
    input  logic clk, rst,
    input  logic in,            // synchronized but bouncy
    output logic level,         // clean level
    output logic pressed        // one-cycle pulse on each clean rising edge
);
    logic [$clog2(STABLE)-1:0] count;
    logic level_d;
 
    // level follows in only after in has held a new value for STABLE cycles
    always_ff @(posedge clk)
        if (rst)                      begin count <= '0; level <= 1'b0; end
        else if (in == level)         count <= '0;
        else if (count == STABLE-1)   begin level <= in; count <= '0; end
        else                          count <= count + 1'b1;
 
    // edge detector
    always_ff @(posedge clk) level_d <= level;
    assign pressed = level & ~level_d;
endmodule