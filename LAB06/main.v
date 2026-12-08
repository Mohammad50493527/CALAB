`timescale 1ns / 1ps

// =========================================================================
// 1. TOP-LEVEL MODULE (The Motherboard)
// =========================================================================
module top_alu_system (
    input wire clk,
    input wire pbin,
    input wire [15:0] physical_sw,
    output wire [15:0] physical_leds
);
    wire rst_clean;
    wire [31:0] switch_data;
    reg [31:0] led_write_data;

    debouncer rst_db (
        .clk(clk), .pbin(pbin), .pbout(rst_clean)
    );

    leds switch_reader (
        .clk(clk), .rst(rst_clean), .btns(16'd0), .writeData(32'd0),
        .writeEnable(1'b0), .readEnable(1'b1), .memAddress(30'd0),
        .switches(physical_sw), .readData(switch_data)
    );

    switches led_writer (
        .clk(clk), .rst(rst_clean), .writeData(led_write_data),
        .writeEnable(1'b1), .readEnable(1'b0), .memAddress(30'd0),
        .readData(), .leds(physical_leds)
    );

    // Fixed Operands for Lab 6
    wire [31:0] operand_a = 32'h10101010;
    wire [31:0] operand_b = 32'h01010101;
    wire [31:0] alu_result;
    wire alu_zero;

    ALU alu_inst (
        .A(operand_a), .B(operand_b),
        .ALUControl({1'b0, switch_data[2:0]}),  // Lower 3 switches control ALU
        .ALUResult(alu_result), .Zero(alu_zero)
    );
```[cite: 20]

### Lines 83-124 (`debouncer` continuation, `leds`, and `switches`)

```verilog
    reg [19:0] counter = 0;
    reg state = 0;
    always @(posedge clk) begin
        if (pbin !== state) begin
            counter <= counter + 1'b1;
            if (counter == 20'hFFFFF) begin
                state <= pbin;
                counter <= 0;
            end
        end else counter <= 0;
    end
    assign pbout = state;
endmodule

// =========================================================================
// 4. LEDS MODULE (Switch Reader Interface)
// =========================================================================
module leds (
    input wire clk, input wire rst, input wire [15:0] btns, input wire [31:0] writeData,
    input wire writeEnable, input wire readEnable, input wire [29:0] memAddress,
    input wire [15:0] switches, output reg [31:0] readData
);
    always @(posedge clk or posedge rst) begin
        if (rst) readData <= 32'd0;
        else if (readEnable) readData <= {16'd0, switches};
    end
endmodule

// =========================================================================
// 5. SWITCHES MODULE (LED Writer Interface)
// =========================================================================
module switches (
    input wire clk, input wire rst, input wire [31:0] writeData, input wire writeEnable,
    input wire readEnable, input wire [29:0] memAddress, output reg [31:0] readData,
    output reg [15:0] leds
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            leds <= 16'd0; readData <= 32'd0;
        end else if (writeEnable) leds <= writeData[15:0];
    end
endmodule
```[cite: 21]

*(Note: Lines 44-82 are skipped between the two screenshots; let me know if you want to upload that middle section as well.)*