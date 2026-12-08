module top_memory_system (
    input  wire        clk,
    input  wire        pbin,
    input  wire        pbstart,
    input  wire [15:0] physical_sw,
    output wire [15:0] physical_leds
);

    // ----------- buttons -----------
    wire rst_clean, start_clean;

    debouncer rst_db   (.clk(clk), .pbin(pbin),    .pbout(rst_clean));
    debouncer start_db (.clk(clk), .pbin(pbstart), .pbout(start_clean));

    // rising edge of the clean start button -> one-clock pulse
    reg start_d;
    always @(posedge clk or posedge rst_clean) begin
        if (rst_clean) start_d <= 1'b0;
        else           start_d <= start_clean;
    end
    wire start_pulse = start_clean & ~start_d;

    // ----------- FSM acting as the processor -----------
    wire [31:0] address, writeData, readData;
    wire        readEnable, writeEnable;
    wire [2:0]  state;

    mem_test_fsm u_fsm (
        .clk(clk), .rst(rst_clean), .start(start_pulse),
        .readData(readData),
        .address(address),
        .readEnable(readEnable), .writeEnable(writeEnable),
        .writeData(writeData),
        .state(state)
    );

    // ----------- memory system -----------
    addressDecoderTop u_mem_sys (
        .clk(clk), .rst(rst_clean),
        .address(address),
        .readEnable(readEnable), .writeEnable(writeEnable),
        .writeData(writeData),
        .switches(physical_sw),
        .readData(readData),
        .leds(physical_leds)
    );

endmodule