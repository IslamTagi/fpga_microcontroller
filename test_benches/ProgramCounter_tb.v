/*
ProgramCounter Testbench
----------------------------
By: Sergio Lopez Rubio
Date: 26.03.2025

Description
------------
Testbench for ProgramCounter.
Tests:
 - resetting the PC (reset = 1 → address = 0)
 - loading a specific address (load = 1 → address = load_value)
 - incrementing the address (increment = 1 → address++)
 - verifying correct prioritization of control signals:
	  - reset has highest priority
	  - then load
	  - then increment
*/


`timescale 1 ns/100 ps

module ProgramCounter_tb;

// parameters
localparam ADDRESS_SIZE = 3;

//inputs
reg clock;
reg reset;
reg increment_enable;
reg load_enable;
reg [ADDRESS_SIZE-1:0] load_value;

// outputs
wire [ADDRESS_SIZE-1:0] address;
wire pc_held;

ProgramCounter 
#(
   .ADDRESS_SIZE  (ADDRESS_SIZE)
)
ProgramCounter_dut
(
   .clock         	(clock),
   .reset         	(reset),
   .increment_enable (increment_enable),
   .load_pc          (load_enable),
   .load_value    	(load_value),
   .address       	(address),
   .pc_held          (pc_held)
);

// Clock generation
always #5 clock = ~clock;

initial
begin

   $display("%d ns\tProgram Counter Simulation Started",$time);  
   $monitor("%d ns, clock: %b, reset: %b, increment: %d, load: %b, load_value: %d, address: %d",
   $time, clock, reset, increment_enable, load_enable, load_value, address);

   // init inputs = 0
   clock =       			1'b0;
   reset =       			1'b1;
   increment_enable =   1'b0;
   load_enable =        1'b0;
   load_value =  			3'b0;

   #5;
   //    clock = 1'b0;
   //    reset = 1'b0;
   //    #10

   // TEST 1 - reset
   #10;
   reset = 1'b0;
   #10;
   if(address == 3'b0)
   begin
      $display("TEST 1: RESET SUCCESS"); 
   end
   else
   begin 
      $display("TEST 1: RESET FAIL"); 
   end

   // TEST 2 - load 
   load_value = 	3'd3;
   load_enable = 	1'b1;
   #10;
   if(address == 3'd3)
   begin
      $display("TEST 2: LOAD SUCCESS"); 
   end
   else
   begin 
      $display("TEST 2: LOAD FAIL"); 
   end

   // TEST 3 - increment 
   load_enable       = 1'b0;
   increment_enable  = 1'b1;
   #30;
   if(address == 3'd6)
   begin
      $display("TEST 3: INCREMENT SUCCESS"); 
   end
   else
   begin 
      $display("TEST 3: INCREMENT FAIL"); 
   end
   #10;
   if(address == 3'd7)
   begin
      $display("TEST 3.2: INCREMENT SUCCESS"); 
   end
   else
   begin 
      $display("TEST 3.2: INCREMENT FAIL"); 
   end

   // TEST 4 - PRIORITIES 1
   load_value =  3'd5;
   load_enable = 1'b1;
   #10;
   if(address == 3'd5)
   begin
      $display("TEST 4: PRIORITIES 1 SUCCESS"); 
   end
   else
   begin 
      $display("TEST 4: PRIORITIES 1 FAIL"); 
   end

   // TEST 5 - PRIORITIES 2
   reset =       1'b1;
   load_value =  3'd5;
   #10;
   if(address == 3'd0)
   begin
      $display("TEST 5: PRIORITIES 2 SUCCESS"); 
   end
   else
   begin 
      $display("TEST 5: PRIORITIES 2 FAIL"); 
   end
   
   reset =       			1'b0;
   load_enable =        1'b0;
   increment_enable =   1'b1;
	#70;


   $display("%t ns\tSimulation Finished", $time);
   $stop;

end

endmodule