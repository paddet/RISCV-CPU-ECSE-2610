`timescale 1ns / 1ps

module display_mux #(
    parameter int DWELL = 17    // passed through to the refresh counter
) (
    input  logic        clk,     // 100 MHz board oscillator
    input  logic [19:0] value,   // four 5-bit character codes, [19:15] leftmost
    output logic [6:0]  seg,
    output logic [3:0]  an
);

    logic [1:0] sel;
    logic [4:0] digit;

    refresh_counter #(.DWELL(DWELL)) u_ref (
        .clk(clk),
        .sel(sel)
    );

    // 4-to-1 multiplexer: which character is on the shared segment bus right now
    always_comb begin
        case (sel)
            2'd0:    digit = value[4:0];     // rightmost
            2'd1:    digit = value[9:5];
            2'd2:    digit = value[14:10];
            2'd3:    digit = value[19:15];   // leftmost
            default: digit = 5'd0;
        endcase
    end

    // 2-to-4 decoder, active low: enable exactly one anode
    always_comb begin
        an = 4'b1111;
        case (sel)
            2'd0:    an[0] = 1'b0;
            2'd1:    an[1] = 1'b0;
            2'd2:    an[2] = 1'b0;
            2'd3:    an[3] = 1'b0;
            default: an   = 4'b1111;
        endcase
    end

    char7seg u_char (.code(digit), .seg(seg));

endmodule