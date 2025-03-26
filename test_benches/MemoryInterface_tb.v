/*
 MemoryInterface Testbench
 ----------------------------
 By: Islam Mohamed
 Date: 26.03.2025
 
 Description
 ------------
 Testbench for MemoryInterface.
 Tests:
    - variability of size (word and address) of generated memory block
    - writing to address
    - reading from address
    - overwriting address
        - with and without clocking
        - with and wihtout write_enable
    - reseting of memory block
*/

`timescale 1 ns/100 ps

module MemoryInterface_tb;

// parameters
localparam WORD_SIZE = 16;
localparam ADDRESS_SIZE = 4;

//inputs
reg clock;
reg reset;
reg [ADDRESS_SIZE-1:0]  address;
reg                     write_enable;
reg [WORD_SIZE-1:0]     write_data;

// outputs
wire [WORD_SIZE-1:0]    read_data;

MemoryInterface
#(
 .WORD_SIZE     (WORD_SIZE),
 .ADDRESS_SIZE  (ADDRESS_SIZE)
)
MemoryInterface_dut
(
 .clock         (clock),
 .reset         (reset),
 .address       (address),
 .write_enable  (write_enable),
 .write_data    (write_data),
 .read_data     (read_data)
);

initial
begin

    $display("%d ns\tSimulation Started",$time);  
    $monitor("%d ns, clock: %b, reset: %b, address: %d, write_enable: %b, write_data: %d, read_data: %d",
              $time, clock, reset, address, write_enable, write_data, read_data);
    
    clock = 1'b1;
    reset = 1'b1;
    #10;
    clock = 1'b0;
    
end

endmodule