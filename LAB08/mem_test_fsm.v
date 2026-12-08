module mem_test_fsm #(
    parameter [31:0] MEM_ADDR = 32'd20
)(
    input  wire        clk,
    input  wire        rst,
    input  wire        start,        // one-clock pulse
    input  wire [31:0] readData,

    output reg  [31:0] address,
    output reg         readEnable,
    output reg         writeEnable,
    output reg  [31:0] writeData,
    output reg  [2:0]  state = 3'd0
);

    localparam [2:0] IDLE          = 3'd0,
                     READ_SWITCHES = 3'd1,
                     WRITE_DATAMEM = 3'd2,
                     READ_DATAMEM  = 3'd3,
                     WRITE_LED     = 3'd4;

    localparam [31:0] LED_ADDR    = 32'd512;
    localparam [31:0] SWITCH_ADDR = 32'd768;

    reg [2:0] nxt;

    // state register
    always @(posedge clk or posedge rst) begin
        if (rst) state <= IDLE;
        else     state <= nxt;
    end

    // next state
    always @(*) begin
        nxt = state;
        case (state)
            IDLE:          if (start) nxt = READ_SWITCHES;
            READ_SWITCHES: nxt = WRITE_DATAMEM;
            WRITE_DATAMEM: nxt = READ_DATAMEM;
            READ_DATAMEM:  nxt = WRITE_LED;
            WRITE_LED:     nxt = IDLE;
            default:       nxt = IDLE;
        endcase
    end

    // outputs
    always @(*) begin
        address     = 32'd0;
        readEnable  = 1'b0;
        writeEnable = 1'b0;
        writeData   = 32'd0;

        case (state)
            READ_SWITCHES: begin
                address    = SWITCH_ADDR;
                readEnable = 1'b1;
            end

            WRITE_DATAMEM: begin
                address     = MEM_ADDR;
                writeData   = readData;       // switch value, returned by the previous read
                writeEnable = 1'b1;
            end

            READ_DATAMEM: begin
                address    = MEM_ADDR;
                readEnable = 1'b1;
            end

            WRITE_LED: begin
                address     = LED_ADDR;
                writeData   = readData;       // value read back from data memory
                writeEnable = 1'b1;
            end

            default: ;
        endcase
    end

endmodule