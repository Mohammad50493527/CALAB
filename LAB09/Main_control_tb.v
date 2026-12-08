`timescale 1ns / 1ps
module MainControl_tb;
reg [6:0] opcode;
wire RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch;
wire [1:0] ALUOp;
MainControl uut(.opcode(opcode), .RegWrite(RegWrite), .ALUSrc(ALUSrc),
                .MemRead(MemRead), .MemWrite(MemWrite), .MemtoReg(MemtoReg),
                .Branch(Branch), .ALUOp(ALUOp));
// expected = {RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch, ALUOp}
task check(input [6:0] op, input [7:0] expected, input [8*6-1:0] name);
reg [7:0] got;
begin
    opcode = op; #10;
    got = {RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch, ALUOp};
    if (got === expected) $display("PASS %s : %b", name, got);
    else $display("FAIL %s : got %b, expected %b", name, got, expected);
end
endtask
initial begin
    check(7'b0110011, 8'b1_0_0_0_0_0_10, "R-TYPE");
    check(7'b0010011, 8'b1_1_0_0_0_0_00, "ADDI  ");
    check(7'b0000011, 8'b1_1_1_0_1_0_00, "LOAD  ");
    check(7'b0100011, 8'b0_1_0_1_0_0_00, "STORE ");
    check(7'b1100011, 8'b0_0_0_0_0_1_01, "BEQ   ");
    check(7'b1111111, 8'b0_0_0_0_0_0_00, "OTHER ");
    $display("MainControl_tb done");
    $finish;
end
endmodule