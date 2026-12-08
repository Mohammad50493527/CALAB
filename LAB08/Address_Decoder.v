`timescale 1ns / 1ps

// Address decoder for the 10-bit local memory map
//
//   address[9:8]   address range   device
//   00, 01         0 - 511         Data Memory   (512 words)
//   10             512 - 767       LEDs          (write only)
//   11             768 - 1023      Switches      (read only)
//
// At most one device is ever enabled. LEDs ignore reads and switches ignore writes.
module AddressDecoder (
    input  wire [1:0] sel,          // address[9:8]
    input  wire       readEnable,
    input  wire       writeEnable,
    output wire       DataMemWrite,
    output wire       DataMemRead,
    output wire       LEDWrite,
    output wire       SwitchReadEnable
);

    wire DataMemSelect = ~sel[1];           // 00 or 01
    wire LEDSelect     =  sel[1] & ~sel[0]; // 10
    wire SwitchSelect  =  sel[1] &  sel[0]; // 11

    assign DataMemWrite     = DataMemSelect & writeEnable;
    assign DataMemRead      = DataMemSelect & readEnable;
    assign LEDWrite         = LEDSelect     & writeEnable;
    assign SwitchReadEnable = SwitchSelect  & readEnable;

endmodule