// ===== TopLevelProcessor.v =====
`timescale 1ns/1ps
// Single-cycle RISC-V processor: add, sub, and, or, lw, sw, beq
module TopLevelProcessor (
    input         clk,
    input         reset,
    output [31:0] PC_out,
    output [31:0] Instruction_out,
    output [31:0] ALU_Result_out
);
    wire [31:0] PC_current, PC_next, PC_plus4, BranchTarget;
    wire [31:0] Instruction, Imm;
    wire [31:0] ReadData1, ReadData2, ALU_B, ALU_Result, MemReadData, WriteBackData;
    wire        Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite, Zero, PCSrc;
    wire [1:0]  ALUOp;
    wire [3:0]  ALUCtrl;

    ProgramCounter PC (.clk(clk), .reset(reset), .PC_in(PC_next), .PC_out(PC_current));
    PCAdder PC_Adder (.PC_in(PC_current), .PC_plus4(PC_plus4));
    InstructionMemory IMEM (.Addr(PC_current), .Instruction(Instruction));

    ControlUnit CU (
        .opcode(Instruction[6:0]), .Branch(Branch), .MemRead(MemRead), .MemtoReg(MemtoReg),
        .ALUOp(ALUOp), .MemWrite(MemWrite), .ALUSrc(ALUSrc), .RegWrite(RegWrite)
    );

    RegisterFile RF (
        .clk(clk), .RegWrite(RegWrite),
        .rs1(Instruction[19:15]), .rs2(Instruction[24:20]), .rd(Instruction[11:7]),
        .WriteData(WriteBackData), .ReadData1(ReadData1), .ReadData2(ReadData2)
    );

    ImmGen IMM (.Instruction(Instruction), .Imm(Imm));

    Mux2 ALUSrc_Mux (.in0(ReadData2), .in1(Imm), .sel(ALUSrc), .out(ALU_B));

    ALUControl ALU_CU (
        .ALUOp(ALUOp), .funct3(Instruction[14:12]), .funct7_5(Instruction[30]),
        .ALUControl_out(ALUCtrl)
    );

    ALU ALU_Unit (.A(ReadData1), .B(ALU_B), .ALUControl(ALUCtrl), .Result(ALU_Result), .Zero(Zero));

    BranchAdder BR_Adder (.PC_in(PC_current), .Imm(Imm), .BranchTarget(BranchTarget));

    DataMemory DMEM (
        .clk(clk), .MemRead(MemRead), .MemWrite(MemWrite),
        .Addr(ALU_Result), .WriteData(ReadData2), .ReadData(MemReadData)
    );

    Mux2 MemtoReg_Mux (.in0(ALU_Result), .in1(MemReadData), .sel(MemtoReg), .out(WriteBackData));

    assign PCSrc = Branch & Zero;

    Mux2 PC_Mux (.in0(PC_plus4), .in1(BranchTarget), .sel(PCSrc), .out(PC_next));

    assign PC_out          = PC_current;
    assign Instruction_out = Instruction;
    assign ALU_Result_out  = ALU_Result;
endmodule
