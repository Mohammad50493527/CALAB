`timescale 1ns / 1ps

// Testbench for the memory system (address decoder + data memory + LEDs + switches)
//
// Inputs are changed on the falling clock edge and captured by the DUT on the next rising edge.
// A read issued in one cycle gives its data in the following cycle (registered reads).
//
// Memory map used: 0-511 data memory | 512-767 LEDs (write only) | 768-1023 switches (read only)
module MemorySystem_tb;

    reg         clk = 1'b0;
    reg         rst = 1'b1;
    reg  [31:0] address = 32'd0;
    reg         readEnable = 1'b0;
    reg         writeEnable = 1'b0;
    reg  [31:0] writeData = 32'd0;
    reg  [15:0] switches = 16'd0;

    wire [31:0] readData;
    wire [15:0] leds;

    integer errors = 0;
    integer k;

    addressDecoderTop dut (
        .clk(clk), .rst(rst),
        .address(address),
        .readEnable(readEnable), .writeEnable(writeEnable),
        .writeData(writeData),
        .switches(switches),
        .readData(readData),
        .leds(leds)
    );

    always #5 clk = ~clk;     // 100 MHz

    // ----------- separate decoder instance used for the exhaustive enable check -----------
    reg  [1:0] c_sel = 2'b00;
    reg        c_rd = 1'b0;
    reg        c_wr = 1'b0;
    wire       c_dmw, c_dmr, c_ledw, c_swr;
    reg        e_dmw, e_dmr, e_ledw, e_swr;

    AddressDecoder chk_dec (
        .sel(c_sel), .readEnable(c_rd), .writeEnable(c_wr),
        .DataMemWrite(c_dmw), .DataMemRead(c_dmr),
        .LEDWrite(c_ledw), .SwitchReadEnable(c_swr)
    );

    initial begin
        $dumpfile("MemorySystem_tb.vcd");
        $dumpvars(0, MemorySystem_tb);

        // -----------------------------------------------------------------
        // 0. Reset
        // -----------------------------------------------------------------
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        if (leds === 16'h0000 && readData === 32'h0) $display("[PASS] 0  after reset: leds = 0, readData = 0");
        else begin errors = errors + 1; $display("[FAIL] 0  after reset: leds = %h, readData = %h", leds, readData); end

        // -----------------------------------------------------------------
        // 1. Write data memory (addresses in both 0-255 and 256-511 halves)
        // -----------------------------------------------------------------
        @(negedge clk);
        address = 32'd10;  writeData = 32'hDEADBEEF;  writeEnable = 1'b1;
        #1;
        if (dut.DataMemWrite === 1'b1 && dut.LEDWrite === 1'b0 && dut.SwitchReadEnable === 1'b0 && dut.DataMemRead === 1'b0)
            $display("[PASS] 1a write to address 10 enables only the data memory");
        else begin errors = errors + 1; $display("[FAIL] 1a decoder enables wrong for write to address 10"); end

        @(negedge clk);
        address = 32'd0;    writeData = 32'hA5A5A5A5;  writeEnable = 1'b1;
        @(negedge clk);
        address = 32'd256;  writeData = 32'h0F0F0F0F;  writeEnable = 1'b1;
        @(negedge clk);
        address = 32'd511;  writeData = 32'h12345678;  writeEnable = 1'b1;
        @(negedge clk);
        writeEnable = 1'b0;

        if (leds === 16'h0000) $display("[PASS] 1b data memory writes did not touch the LEDs");
        else begin errors = errors + 1; $display("[FAIL] 1b leds changed to %h", leds); end

        // -----------------------------------------------------------------
        // 2. Read data memory back
        // -----------------------------------------------------------------
        @(negedge clk);
        address = 32'd10;  readEnable = 1'b1;
        #1;
        if (dut.DataMemRead === 1'b1 && dut.DataMemWrite === 1'b0 && dut.LEDWrite === 1'b0 && dut.SwitchReadEnable === 1'b0)
            $display("[PASS] 2a read of address 10 enables only the data memory");
        else begin errors = errors + 1; $display("[FAIL] 2a decoder enables wrong for read of address 10"); end
        @(negedge clk);
        if (readData === 32'hDEADBEEF) $display("[PASS] 2b DM[10]  = %h", readData);
        else begin errors = errors + 1; $display("[FAIL] 2b DM[10]  = %h, expected DEADBEEF", readData); end

        address = 32'd0;
        @(negedge clk);
        if (readData === 32'hA5A5A5A5) $display("[PASS] 2c DM[0]   = %h", readData);
        else begin errors = errors + 1; $display("[FAIL] 2c DM[0]   = %h, expected A5A5A5A5", readData); end

        address = 32'd256;
        @(negedge clk);
        if (readData === 32'h0F0F0F0F) $display("[PASS] 2d DM[256] = %h", readData);
        else begin errors = errors + 1; $display("[FAIL] 2d DM[256] = %h, expected 0F0F0F0F", readData); end

        address = 32'd511;
        @(negedge clk);
        if (readData === 32'h12345678) $display("[PASS] 2e DM[511] = %h", readData);
        else begin errors = errors + 1; $display("[FAIL] 2e DM[511] = %h, expected 12345678", readData); end

        readEnable = 1'b0;
        @(negedge clk);
        if (readData === 32'h0) $display("[PASS] 2f readData returns to 0 when no read is active");
        else begin errors = errors + 1; $display("[FAIL] 2f readData = %h when idle", readData); end

        // -----------------------------------------------------------------
        // 3. Overwrite a data memory location
        // -----------------------------------------------------------------
        @(negedge clk);
        address = 32'd10;  writeData = 32'hCAFEF00D;  writeEnable = 1'b1;
        @(negedge clk);
        writeEnable = 1'b0;
        readEnable = 1'b1;
        @(negedge clk);
        readEnable = 1'b0;
        if (readData === 32'hCAFEF00D) $display("[PASS] 3  DM[10] overwritten = %h", readData);
        else begin errors = errors + 1; $display("[FAIL] 3  DM[10] = %h, expected CAFEF00D", readData); end

        // -----------------------------------------------------------------
        // 4. Write the LEDs (address 528 = 0x210 as in the lab example)
        // -----------------------------------------------------------------
        @(negedge clk);
        address = 32'd528;  writeData = 32'hFFFFBEEF;  writeEnable = 1'b1;
        #1;
        if (dut.LEDWrite === 1'b1 && dut.DataMemWrite === 1'b0 && dut.SwitchReadEnable === 1'b0 && dut.DataMemRead === 1'b0)
            $display("[PASS] 4a write to address 528 enables only the LED interface");
        else begin errors = errors + 1; $display("[FAIL] 4a decoder enables wrong for write to address 528"); end
        @(negedge clk);
        writeEnable = 1'b0;
        if (leds === 16'hBEEF) $display("[PASS] 4b leds = %h (upper 16 bits of writeData ignored)", leds);
        else begin errors = errors + 1; $display("[FAIL] 4b leds = %h, expected BEEF", leds); end

        // last LED address
        address = 32'd767;  writeData = 32'h00001234;  writeEnable = 1'b1;
        @(negedge clk);
        writeEnable = 1'b0;
        if (leds === 16'h1234) $display("[PASS] 4c write to address 767 -> leds = %h", leds);
        else begin errors = errors + 1; $display("[FAIL] 4c leds = %h, expected 1234", leds); end

        // data memory must be unchanged, including the locations the LED local address would alias to
        address = 32'd10;  readEnable = 1'b1;
        @(negedge clk);
        if (readData === 32'hCAFEF00D) $display("[PASS] 4d DM[10] still %h after LED writes", readData);
        else begin errors = errors + 1; $display("[FAIL] 4d DM[10] = %h", readData); end
        address = 32'd16;
        @(negedge clk);
        if (readData === 32'h0) $display("[PASS] 4e DM[16] still 0 (LED write did not alias into memory)");
        else begin errors = errors + 1; $display("[FAIL] 4e DM[16] = %h", readData); end
        address = 32'd255;
        @(negedge clk);
        if (readData === 32'h0) $display("[PASS] 4f DM[255] still 0");
        else begin errors = errors + 1; $display("[FAIL] 4f DM[255] = %h", readData); end
        readEnable = 1'b0;

        // -----------------------------------------------------------------
        // 5. Read the switches (address 848 = 0x350 as in the lab example)
        // -----------------------------------------------------------------
        @(negedge clk);
        switches = 16'hA55A;
        address = 32'd848;  readEnable = 1'b1;
        #1;
        if (dut.SwitchReadEnable === 1'b1 && dut.DataMemRead === 1'b0 && dut.DataMemWrite === 1'b0 && dut.LEDWrite === 1'b0)
            $display("[PASS] 5a read of address 848 enables only the switch interface");
        else begin errors = errors + 1; $display("[FAIL] 5a decoder enables wrong for read of address 848"); end
        @(negedge clk);
        readEnable = 1'b0;
        if (readData === 32'h0000A55A) $display("[PASS] 5b switches read = %h", readData);
        else begin errors = errors + 1; $display("[FAIL] 5b switches read = %h, expected 0000A55A", readData); end

        @(negedge clk);
        if (readData === 32'h0) $display("[PASS] 5c readData returns to 0 after the switch read");
        else begin errors = errors + 1; $display("[FAIL] 5c readData = %h when idle", readData); end

        // last switch address, new switch value
        switches = 16'h1234;
        address = 32'd1023;  readEnable = 1'b1;
        @(negedge clk);
        readEnable = 1'b0;
        if (readData === 32'h00001234) $display("[PASS] 5d read of address 1023 -> %h", readData);
        else begin errors = errors + 1; $display("[FAIL] 5d readData = %h, expected 00001234", readData); end

        // -----------------------------------------------------------------
        // 6. Illegal directions: write to switches, read from LEDs
        // -----------------------------------------------------------------
        @(negedge clk);
        address = 32'd800;  writeData = 32'hFFFFFFFF;  writeEnable = 1'b1;
        #1;
        if (dut.DataMemWrite === 1'b0 && dut.LEDWrite === 1'b0 && dut.SwitchReadEnable === 1'b0)
            $display("[PASS] 6a write to the switch range enables nothing");
        else begin errors = errors + 1; $display("[FAIL] 6a write to switch range enabled a device"); end

        @(negedge clk);
        writeEnable = 1'b0;
        if (leds === 16'h1234) $display("[PASS] 6b leds unchanged by write to switch range");
        else begin errors = errors + 1; $display("[FAIL] 6b leds = %h", leds); end
        address = 32'd288;  readEnable = 1'b1;
        @(negedge clk);
        if (readData === 32'h0) $display("[PASS] 6c DM[288] unchanged by write to switch range");
        else begin errors = errors + 1; $display("[FAIL] 6c DM[288] = %h", readData); end

        address = 32'd528;
        #1;
        if (dut.DataMemRead === 1'b0 && dut.SwitchReadEnable === 1'b0)
            $display("[PASS] 6d read of the LED range enables nothing");
        else begin errors = errors + 1; $display("[FAIL] 6d read of LED range enabled a device"); end
        @(negedge clk);
        readEnable = 1'b0;
        if (readData === 32'h0) $display("[PASS] 6e read of the LED range returns 0");
        else begin errors = errors + 1; $display("[FAIL] 6e readData = %h", readData); end

        // -----------------------------------------------------------------
        // 7. Only the 10 least significant address bits are used
        // -----------------------------------------------------------------
        @(negedge clk);
        address = 32'h0000_040A;  writeData = 32'h77777777;  writeEnable = 1'b1;  // 1034 -> same as 10
        @(negedge clk);
        writeEnable = 1'b0;
        address = 32'd10;  readEnable = 1'b1;
        @(negedge clk);
        readEnable = 1'b0;
        if (readData === 32'h77777777) $display("[PASS] 7  address bit 10 is ignored (write to 1034 landed in DM[10])");
        else begin errors = errors + 1; $display("[FAIL] 7  DM[10] = %h, expected 77777777", readData); end

        // -----------------------------------------------------------------
        // 8. Reset clears the LEDs
        // -----------------------------------------------------------------
        @(negedge clk);
        rst = 1'b1;
        @(negedge clk);
        rst = 1'b0;
        if (leds === 16'h0000) $display("[PASS] 8  reset cleared the LEDs");
        else begin errors = errors + 1; $display("[FAIL] 8  leds = %h after reset", leds); end

        // -----------------------------------------------------------------
        // 9. Decoder: all select / read / write combinations, one device at a time
        // -----------------------------------------------------------------
        for (k = 0; k < 16; k = k + 1) begin
            c_sel = k[3:2];
            c_rd  = k[1];
            c_wr  = k[0];
            #1;

            e_dmw  = ~c_sel[1] & c_wr;
            e_dmr  = ~c_sel[1] & c_rd;
            e_ledw =  c_sel[1] & ~c_sel[0] & c_wr;
            e_swr  =  c_sel[1] &  c_sel[0] & c_rd;

            if (c_dmw !== e_dmw || c_dmr !== e_dmr || c_ledw !== e_ledw || c_swr !== e_swr) begin
                errors = errors + 1;
                $display("[FAIL] 9  sel=%b rd=%b wr=%b -> DMW=%b DMR=%b LEDW=%b SWR=%b",
                         c_sel, c_rd, c_wr, c_dmw, c_dmr, c_ledw, c_swr);
            end
            else if (((c_dmw | c_dmr) + c_ledw + c_swr) > 1) begin
                errors = errors + 1;
                $display("[FAIL] 9  more than one device enabled for sel=%b rd=%b wr=%b", c_sel, c_rd, c_wr);
            end
        end
        $display("[DONE] 9  decoder checked for all 16 (select, read, write) combinations");

        // -----------------------------------------------------------------
        if (errors == 0) $display("\nMemorySystem_tb: ALL TESTS PASSED");
        else             $display("\nMemorySystem_tb: %0d TEST(S) FAILED", errors);
        #20 $finish;
    end

endmodule