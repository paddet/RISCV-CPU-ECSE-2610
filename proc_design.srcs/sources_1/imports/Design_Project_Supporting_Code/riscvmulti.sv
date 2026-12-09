`timescale 1ns / 1ps
// riscvmulti.sv - multicycle RISC-V processor (design project, Part E).
// Starter to complete. Figure 7 is the datapath, and Figure 1 shows how a processor connects to
// its memories. The module headers below are a suggested hierarchy:
//
//   top          processor + one memory for instructions and data     write the body
//   riscvmulti   your Part D controller + the datapath                write the body
//   datapath     Figure 7                                              write the body
//
// Keep the ports of top as they are: riscv_tb.sv and board_top.sv use them. You may change the
// ports of riscvmulti and datapath if your hierarchy diagram calls for it.
//
// Also needed: controller.sv from Part D; alu.sv, extend.sv, mux2.sv, mux3.sv from Part B;
// mem.sv (provided); register.sv from Lab 6; regfile.sv from Lab 8.
//
// Instructions: lw, sw, add, sub, and, or, slt, addi, andi, ori, slti, beq, jal.

module top (
    input  logic        clk, reset,
    output logic [31:0] WriteData, DataAdr,         // memory interface, tapped out for testing
    output logic        MemWrite,
    output logic [31:0] PC                          // tapped out for the board display in Part F
);

    logic [31:0] ReadData;

    // TODO: processor. Instantiate riscvmulti. Its memory address is DataAdr.
    riscvmulti rvmulti (
        .clk       (clk),
        .reset     (reset),
        .MemWrite  (MemWrite),
        .Adr       (DataAdr),
        .WriteData (WriteData),
        .ReadData  (ReadData),
        .PC        (PC)
    );
    // TODO: memory. Instantiate mem with 64 words and FILE = "riscvtest.hex".
    //       The one memory holds the program and the data.
    mem #(.WORDS(64), .FILE("riscvtest.hex")) memory (
        .clk (clk),
        .we  (MemWrite),
        .a   (DataAdr),
        .wd  (WriteData),
        .rd  (ReadData)
    );
    
endmodule

module riscvmulti (
    input  logic        clk, reset,
    output logic        MemWrite,
    output logic [31:0] Adr, WriteData,
    input  logic [31:0] ReadData,
    output logic [31:0] PC
);

    // TODO: declare the signals that run between the controller and the datapath.
    //       Instantiate your controller from Part D. Its op, funct3, and funct7b5 inputs are fields of Instr.
    //       Instantiate the datapath.
    logic [31:0] Instr;
    logic        Zero;
    logic [2:0]  ImmSrc;
    logic [1:0]  ALUSrcA, ALUSrcB, ResultSrc;
    logic        AdrSrc;
    logic [2:0]  ALUControl;
    logic        IRWrite, PCWrite, RegWrite;
    
    controller c (
        .clk        (clk),
        .reset      (reset),
        .op         (Instr[6:0]),
        .funct3     (Instr[14:12]),
        .funct7b5   (Instr[30]),
        .Zero       (Zero),
        .ImmSrc     (ImmSrc),
        .ALUSrcA    (ALUSrcA),
        .ALUSrcB    (ALUSrcB),
        .ResultSrc  (ResultSrc),
        .AdrSrc     (AdrSrc),
        .ALUControl (ALUControl),
        .IRWrite    (IRWrite),
        .PCWrite    (PCWrite),
        .RegWrite   (RegWrite),
        .MemWrite   (MemWrite)
    );
    
     datapath dp (
        .clk        (clk),
        .reset      (reset),
        .ImmSrc     (ImmSrc),
        .ALUSrcA    (ALUSrcA),
        .ALUSrcB    (ALUSrcB),
        .ResultSrc  (ResultSrc),
        .AdrSrc     (AdrSrc),
        .ALUControl (ALUControl),
        .IRWrite    (IRWrite),
        .PCWrite    (PCWrite),
        .RegWrite   (RegWrite),
        .Zero       (Zero),
        .Instr      (Instr),
        .Adr        (Adr),
        .WriteData  (WriteData),
        .ReadData   (ReadData),
        .PC         (PC)
    );
endmodule

module datapath (
    input  logic        clk, reset,
    input  logic [2:0]  ImmSrc,
    input  logic [1:0]  ALUSrcA, ALUSrcB,
    input  logic [1:0]  ResultSrc,
    input  logic        AdrSrc,
    input  logic [2:0]  ALUControl,
    input  logic        IRWrite, PCWrite,
    input  logic        RegWrite,
    output logic        Zero,
    output logic [31:0] Instr,          // to the controller
    output logic [31:0] Adr,            // memory address
    output logic [31:0] WriteData,      // memory write data
    input  logic [31:0] ReadData,       // memory read data
    output logic [31:0] PC
);


    logic [31:0] OldPC;
    logic [31:0] Data;
    logic [31:0] A;
    logic [31:0] ImmExt;
    logic [31:0] SrcA;
    logic [31:0] SrcB;
    logic [31:0] ALUResult;
    logic [31:0] ALUOut;
    logic [31:0] Result;
    
    register #(32) PCNextPCRegister (
        .clk(clk),
        .rst(reset),
        .en(PCWrite),
        .d(Result),
        .q(PC)
    );
    
    mux2 #(32) PCAdrMux (
        .d0(PC),
        .d1(Result),
        .s(AdrSrc),
        .y(Adr)
    );
    
    register #(32) PCOldPCRegister (
        .clk(clk),
        .rst(reset),
        .en(IRWrite),
        .d(PC),
        .q(OldPC)
    );
    
    register #(32) PCInstrRegister (
        .clk(clk),
        .rst(reset),
        .en(IRWrite),
        .d(ReadData),
        .q(Instr)
    );
    
    register #(32) ReadDataDataRegister (
        .clk(clk),
        .rst(reset),
        .en(1'b1),
        .d(ReadData),
        .q(Data)
    );
    
    logic [31:0] rd1IM;
    logic [31:0] rd2IM;
    
    
    regfile RegisterFile (
        .clk(clk),
        .we3(RegWrite),     
        .a1(Instr[19:15]), 
        .a2(Instr[24:20]),     
        .a3(Instr[11:7]),          
        .wd3(Result),  
        .rd1(rd1IM), 
        .rd2(rd2IM)   
    );
    
    extend extend(
        .instr(Instr[31:7]),
        .immsrc(ImmSrc),
        .immext(ImmExt)
    );
    
    register #(32) RD1A (
        .clk(clk),
        .rst(reset),
        .en(1'b1),
        .d(rd1IM),
        .q(A)
    );
    
    register #(32) RD2WriteData (
        .clk(clk),
        .rst(reset),
        .en(1'b1),
        .d(rd2IM),
        .q(WriteData)
    );
        
    
    mux3 #(32) SrcAMux (
        .d0(PC),
        .d1(OldPC),
        .d2(A),
        .s(ALUSrcA),
        .y(SrcA)
    );
    
    mux3 #(32) SrcBMux (
        .d0(WriteData),
        .d1(ImmExt),
        .d2(32'd4),
        .s(ALUSrcB),
        .y(SrcB)
    );
    
    alu alu (
        .a(SrcA), 
        .b(SrcB),
        .alucontrol(ALUControl),
        .result(ALUResult),
        .zero(Zero)
    );
    
    register #(32) ALUReg (
        .clk(clk),
        .rst(reset),
        .en(1'b1),
        .d(ALUResult),
        .q(ALUOut)
    );
    
    mux3 #(32) ResultMux (
        .d0(ALUOut),
        .d1(Data),
        .d2(ALUResult),
        .s(ResultSrc),
        .y(Result)
    );

endmodule
