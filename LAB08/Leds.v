module leds (
    input  wire        clk,
    input  wire        rst,
    input  wire [15:0] btns,
    input  wire [31:0] writeData,
    input  wire        writeEnable,
    input  wire        readEnable,
    input  wire [29:0] memAddress,
    input  wire [15:0] switches,
    output reg  [31:0] readData = 32'd0
);

    always @(posedge clk or posedge rst) begin
        if (rst)
            readData <= 32'd0;
        else if (readEnable)
            readData <= {16'd0, switches};
    end

endmodule