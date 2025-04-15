/*
 ProgramCounter Testbench
 ----------------------------
 By: Sergio Lopez Rubio
 Date: 26.03.2025
 
 Description
 ------------
 Testbench for ProgramCounter.
 Tests:
    -
*/

`timescale 1 ns/100 ps

module ProgramCounter_tb;

// parameters
localparam ADDRESS_SIZE = 3;

//inputs
reg clock;
reg reset;
reg increment;
reg load;
reg [ADDRESS_SIZE-1:0] load_value;

// outputs
wire [ADDRESS_SIZE-1:0] address;

ProgramCounter 
#(
 .ADDRESS_SIZE  (ADDRESS_SIZE)
)
ProgramCounter_dut
(
	.clock         (clock),
	.reset         (reset),
	.address       (address),
	.increment 		(increment),
	.load				(load),
	.load_value    (load_value),
	.address    	(address)
);

initial
begin

    $display("%d ns\tProgram Counter Simulation Started",$time);  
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
    #10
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
    
end

endmodule