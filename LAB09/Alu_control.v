module ALUControl(
    input [1:0] ALUOp,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg [3:0] ALUCtrl
);
always @(*) begin
    case(ALUOp)
        2'b00: ALUCtrl = 4'b0000; // LW SW ADDI -> ADD
        2'b01: ALUCtrl = 4'b0001; // BEQ -> SUB
        2'b10: begin              // R-Type
            case({funct7,funct3})
                {7'b0000000,3'b000}: ALUCtrl = 4'b0000; // ADD
                {7'b0100000,3'b000}: ALUCtrl = 4'b0001; // SUB
                {7'b0000000,3'b111}: ALUCtrl = 4'b0010; // AND
                {7'b0000000,3'b110}: ALUCtrl = 4'b0011; // OR
                {7'b0000000,3'b100}: ALUCtrl = 4'b0100; // XOR
                {7'b0000000,3'b001}: ALUCtrl = 4'b0101; // SLL
                {7'b0000000,3'b101}: ALUCtrl = 4'b0110; // SRL
                default:              ALUCtrl = 4'b1111;
            endcase
        end
        default: ALUCtrl = 4'b1111;
    endcase
end
endmodule