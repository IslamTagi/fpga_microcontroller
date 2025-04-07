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
    
    // reset memory block
    clock = 1'b1;
    reset = 1'b1;
    address = 0;
    write_enable = 1'b0;
    write_data = {WORD_SIZE{1'b0}};
    #10;
    clock = 1'b0;
    reset = 1'b0;
    #10
    
    // TEST 1 - writing and reading from address
    write_enable = 1'b1;
    address = 8;
    write_data = {WORD_SIZE{1'b1}};
    clock = 1'b1;
    #10;
    if(read_data == 16'hFFFF)
    begin
        $display("TEST 1:1 WRITE SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:1 WRITE FAIL"); 
    end
    
    clock = 1'b0;
    write_enable = 1'b0;
    #10
    if(read_data == 16'hFFFF)
    begin
        $display("TEST 1:2 READ SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:2 READ FAIL"); 
    end
    
    // TEST 2 - overwriting address
    write_enable = 1'b1;
    address = 8;
    write_data = {{(WORD_SIZE/4){1'b1}},{(WORD_SIZE/4){1'b0}},{(WORD_SIZE/4){1'b1}},{(WORD_SIZE/4){1'b0}}};
    clock = 1'b1;
    #10;
    if(read_data == 16'hF0F0)
    begin
        $display("TEST 2:1 OVERWRITE SUCCESS"); 
    end
    else
    begin
        $display("TEST 2:1 OVERWRITE FAIL"); 
    end
    clock = 1'b0;
    write_enable = 1'b0;
    #10;
    
    write_enable = 1'b1;
    address = 8;
    write_data = {{(WORD_SIZE/4){1'b0}},{(WORD_SIZE/4){1'b1}},{(WORD_SIZE/4){1'b1}},{(WORD_SIZE/4){1'b0}}};
    #10;
    if(read_data == 16'hF0F0) // --> not overwritten because not clocked
    begin
        $display("TEST 2:2 UNCLOCKED OVERWRITE SUCCESS"); 
    end
    else
    begin
        $display("TEST 2:2 UNCLOCKED OVERWRITE FAIL"); 
    end
    
    // TEST 3 - resetting data
    reset = 1'b1;
    write_enable = 1'b1;
    address = 16'hXXXX;
    clock = 1'b1;
    #10;
    if(read_data == 16'h0000) // --> not overwritten because not clocked
    begin
        $display("TEST 3:1 RESET SUCCESS"); 
    end
    else
    begin
        $display("TEST 3:1 RESET FAIL"); 
    end
    clock = 1'b0;
    reset = 1'b0;
    write_enable = 1'b0;
    
    
    // TEST 4 - writing first
    #10;
    reset = 1'b0;
    write_enable = 1'b1;
    write_data = 16'hF00D;
    address = 16'h0;
    clock = 1'b1;
    #10;
    if(read_data == 16'hF00D)
    begin
        $display("TEST 3:1 REGISTER 0 SUCCESS"); 
    end
    else
    begin
        $display("TEST 3:1 REGISTER 0 FAIL"); 
    end
    clock = 1'b0;
    reset = 1'b0;
    write_enable = 1'b0;
    
    
    
    
end

endmodule