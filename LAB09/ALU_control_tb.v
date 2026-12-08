module ALUControl_tb;
reg [1:0] ALUOp;
reg [2:0] funct3;
reg [6:0] funct7;
wire [3:0] ALUCtrl;
ALUControl uut(.ALUOp(ALUOp), .funct3(funct3),
               .funct7(funct7), .ALUCtrl(ALUCtrl));
task check(input [1:0] op, input [6:0] f7, input [2:0] f3,
           input [3:0] expected, input [8*6-1:0] name);
begin
    ALUOp = op; funct7 = f7; funct3 = f3; #10;
    if (ALUCtrl === expected) $display("PASS %s : %b", name, ALUCtrl);
    else $display("FAIL %s : got %b, expected %b", name, ALUCtrl, expected);
end
endtask
initial begin
    check(2'b00, 7'b0000000, 3'b000, 4'b0000, "LW/SW ");
    check(2'b01, 7'b0000000, 3'b000, 4'b0001, "BEQ   ");
    check(2'b10, 7'b0000000, 3'b000, 4'b0000, "ADD   ");
    check(2'b10, 7'b0100000, 3'b000, 4'b0001, "SUB   ");
    check(2'b10, 7'b0000000, 3'b111, 4'b0010, "AND   ");
    check(2'b10, 7'b0000000, 3'b110, 4'b0011, "OR    ");
    check(2'b10, 7'b0000000, 3'b100, 4'b0100, "XOR   ");
    check(2'b10, 7'b0000000, 3'b001, 4'b0101, "SLL   ");
    check(2'b10, 7'b0000000, 3'b101, 4'b0110, "SRL   ");
    check(2'b10, 7'b1111111, 3'b011, 4'b1111, "INVAL ");
    check(2'b11, 7'b0000000, 3'b000, 4'b1111, "ALUOP3");
    $display("ALUControl_tb done");
    $finish;
end
endmodule