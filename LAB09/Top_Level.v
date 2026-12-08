module TopLevel(
    input clk,
    input rst,
    input btn,
    input [9:0] SW,
    output [11:0] LED
);
wire btn_pulse;
wire [6:0] opcode;
wire [2:0] funct3 = SW[2:0];
wire [6:0] funct7 = SW[9:3];
wire RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch;
wire [1:0] ALUOp;
wire [3:0] ALUCtrl;
debounce DB(.clk(clk), .btn(btn), .btn_pulse(btn_pulse));
FSM F1(.clk(clk), .rst(rst), .btn(btn_pulse), .opcode(opcode));
MainControl MC(.opcode(opcode), .RegWrite(RegWrite), .ALUSrc(ALUSrc),
               .MemRead(MemRead), .MemWrite(MemWrite), .MemtoReg(MemtoReg),
               .Branch(Branch), .ALUOp(ALUOp));
ALUControl AC(.ALUOp(ALUOp), .funct3(funct3),
              .funct7(funct7), .ALUCtrl(ALUCtrl));
assign LED[0]    = RegWrite;
assign LED[1]    = ALUSrc;
assign LED[2]    = MemRead;
assign LED[3]    = MemWrite;
assign LED[4]    = MemtoReg;
assign LED[5]    = Branch;
assign LED[7:6]  = ALUOp;
assign LED[11:8] = ALUCtrl;
endmodule