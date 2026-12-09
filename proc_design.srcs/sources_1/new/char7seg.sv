`timescale 1ns / 1ps
module char7seg (
    input  logic [4:0] code,
    output logic [6:0] seg              // active low, g f e d c b a
);
    import chars::*;
    
    always_comb begin
        case (code)
            5'd0:   seg = 7'b1000000;  // 0
            5'd1:   seg = 7'b1111001;  // 1
            5'd2:   seg = 7'b0100100;  // 2
            5'd3:   seg = 7'b0110000;  // 3
            5'd4:   seg = 7'b0011001;  // 4
            5'd5:   seg = 7'b0010010;  // 5
            5'd6:   seg = 7'b0000010;  // 6
            5'd7:   seg = 7'b1111000;  // 7
            5'd8:   seg = 7'b0000000;  // 8
            5'd9:   seg = 7'b0010000;  // 9
            5'd10:  seg = 7'b0001000;  // A
            5'd11:  seg = 7'b0000011;  // b
            5'd12:  seg = 7'b1000110;  // C
            5'd13:  seg = 7'b0100001;  // d
            5'd14:  seg = 7'b0000110;  // E
            5'd15:  seg = 7'b0001110;  // F
            /* ... 5'd1 through 5'd15 exactly as in hex7seg ... */
            C_BLANK:  seg = 7'b1111111;  // all off
            C_DASH:   seg = 7'b0111111;
            C_H:      seg = 7'b0001001;
            C_e:      seg = 7'b0000100;  // e
            C_l:      seg = 7'b1001111;  // l
            C_o:      seg = 7'b0100011;  // o
            C_r:      seg = 7'b0101111;  // r
            C_W_L:    seg = 7'b1000011;  // left W
            C_W_R:    seg = 7'b1100001;  // right W
            
            default:  seg = 7'b1111111;
        endcase
    end
endmodule

