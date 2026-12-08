// ===== ProgramCounter.v =====
`timescale 1ns/1ps
module ProgramCounter (
    input             clk,
    input             reset,
    input      [31:0] PC_in,
    output reg [31:0] PC_out
);
    always @(posedge clk or posedge reset) begin
        if (reset) PC_out <= 32'b0;
        else       PC_out <= PC_in;
    end
endmodule

// ===== PCAdder.v =====
`timescale 1ns/1ps
module PCAdder (
    input  [31:0] PC_in,
    output [31:0] PC_plus4
);
    assign PC_plus4 = PC_in + 4;
endmodule

// ===== BranchAdder.v =====
`timescale 1ns/1ps
module BranchAdder (
    input  [31:0] PC_in,
    input  [31:0] Imm,
    output [31:0] BranchTarget
);
    assign BranchTarget = PC_in + Imm;
endmodule

// ===== Mux2.v =====
`timescale 1ns/1ps
module Mux2 (
    input  [31:0] in0,
    input  [31:0] in1,
    input         sel,
    output [31:0] out
);
    assign out = sel ? in1 : in0;
endmodule

// ===== ImmGen.v =====
`timescale 1ns/1ps
module ImmGen (
    input      [31:0] Instruction,
    output reg [31:0] Imm
);
    always @(*) begin
        case (Instruction[6:0])
            7'b0000011: Imm = {{20{Instruction[31]}}, Instruction[31:20]};                 // lw
            7'b0100011: Imm = {{20{Instruction[31]}}, Instruction[31:25], Instruction[11:7]}; // sw
            7'b1100011: Imm = {{20{Instruction[31]}}, Instruction[7], Instruction[30:25],
                               Instruction[11:8], 1'b0};                                    // beq
            default:    Imm = 32'b0;
        endcase
    end
endmodule
