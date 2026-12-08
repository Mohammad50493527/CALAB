module FSM(
    input clk,
    input rst,
    input btn,
    output reg [6:0] opcode
);
reg [2:0] state;
parameter ADD = 3'd0;
parameter SUB = 3'd1;
parameter LW  = 3'd2;
parameter SW  = 3'd3;
parameter BEQ = 3'd4;
always @(posedge clk or posedge rst) begin
    if(rst)
        state <= ADD;
    else if(btn) begin
        case(state)
            ADD : state <= SUB;
            SUB : state <= LW;
            LW  : state <= SW;
            SW  : state <= BEQ;
            BEQ : state <= ADD;
            default : state <= ADD;
        endcase
    end
end
always @(*) begin
    case(state)
        ADD, SUB: opcode = 7'b0110011; // R-type
        LW:       opcode = 7'b0000011;
        SW:       opcode = 7'b0100011;
        BEQ:      opcode = 7'b1100011;
        default:  opcode = 7'b0110011;
    endcase
end
endmodule