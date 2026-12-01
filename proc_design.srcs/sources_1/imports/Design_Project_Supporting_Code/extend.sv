`timescale 1ns / 1ps
// extend.sv - immediate extension for both processors of the design project.
// Starter to complete in Part B: write the S-, B-, and J-type cases from Table 3.
// The instruction's opcode bits [6:0] carry no immediate, so only bits [31:7] come in.

module extend (
    input  logic [31:7] instr,
    input  logic [2:0]  immsrc,
    output logic [31:0] immext
);

    always_comb
        case (immsrc)
            3'b000:   immext = {{20{instr[31]}}, instr[31:20]};                                  // I-type
            3'b001:   immext = {{20{instr[31]}}, instr[31:25], instr[11:7]};                     // S-type
            3'b010:   immext = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};     // B-type
            3'b011:   immext = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};   // J-type
            3'b100:   immext = {instr[31:12], 5'b00000};                                         // U-type            
            default: immext = 32'bx;
        endcase

endmodule
