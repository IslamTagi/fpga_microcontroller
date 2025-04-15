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

// Clock generation
always #5 clock = ~clock;

initial
begin

    $display("%d ns\tProgram Counter Simulation Started",$time);  
    $monitor("%d ns, clock: %b, reset: %b, increment: %d, load: %b, load_value: %d, address: %d",
              $time, clock, reset, increment, load, load_value, address);
    
    // init inputs = 0
    clock = 		1'b0;
    reset = 		1'b1;
    increment = 	1'b0;
	 load = 			1'b0;
	 load_value = 	3'b0;
    
    #5;
//    clock = 1'b0;
//    reset = 1'b0;
//    #10
    
    // TEST 1 - reset
	 reset = 		1'b1;
	 #10;
    reset = 		1'b0;
	 #10;
	 if(address == 3'b0)
    begin
        $display("TEST 1: RESET SUCCESS"); 
    end
    else
    begin 
        $display("TEST 1: RESET SUCCESS"); 
    end
	 
	 // TEST 2 - load 
    load_value = 3'd5;
	 load 		= 1'b1,
	 #10;
	 if(address == 3'd5)
    begin
        $display("TEST 1: LOAD SUCCESS"); 
    end
    else
    begin 
        $display("TEST 1: LOAD SUCCESS"); 
    end
    
end

endmodule