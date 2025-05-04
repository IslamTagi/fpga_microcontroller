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
    - reseting of memory block
*/

`timescale 1 ns/100 ps

module ReadOnlyMemory_tb;

// parameters
localparam WORD_SIZE = 16;
localparam ADDRESS_SIZE = 2;

//inputs
reg clock;
reg [ADDRESS_SIZE-1:0]  address;
// outputs
wire [WORD_SIZE-1:0]    read_data;

ReadOnlyMemory
#(
 .WORD_SIZE     (WORD_SIZE),
 .ADDRESS_SIZE  (ADDRESS_SIZE)
)
ReadOnlyMemory_dut
(
 .clock         (clock),
 .address       (address),
 .read_data     (read_data)
);

initial
begin

    $display("%d ns\tSimulation Started",$time);  
    $monitor("%d ns, clock: %b, address: %d, read_data: %d",
              $time, clock, address, read_data);
    
    // reset memory block
    clock = 1'b1;
    address = 0;
    #10;
    clock = 1'b0;
    #10
    
    // TEST 1 - writing and reading from address
    address = 0;
    clock = 1'b1;
    if(read_data == 16'h0080)
    begin
        $display("TEST 1:2 READ SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:2 READ FAIL"); 
    end
    
end

endmodule