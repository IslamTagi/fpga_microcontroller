/*
CUjump Testbench
----------------------------
By: Sergio Lopez Rubio
Date: 18.04.2025

Description
------------
Testbench for CUjump module.
Tests:
 - Jump if less than (jlt) and ALU output is negative
 - Jump if equal (jeq) and ALU output is zero
 - Jump if greater than (jgt) and ALU output is positive non-zero
 - No jump if condition is not met
*/

`timescale 1 ns/100 ps

module ControlUnitJump_tb;

// parameters
localparam WORD_SIZE        = 16;
localparam JUMP_GREATER_THAN_SHIFT  = 0;
localparam JUMP_EQUAL_SHIFT         = 1;
localparam JUMP_LESS_THAN_SHIFT     = 2;
localparam INSTR_TYPE_SHIFT         = 15;
// inputs
reg [WORD_SIZE-1:0] 	instruction;
reg 						    zero_flag;
reg 							negative_flag;

// outputs
wire load_enable_PC;

ControlUnitJump 
#(
.WORD_SIZE                  (WORD_SIZE),
.JUMP_GREATER_THAN_SHIFT    (JUMP_GREATER_THAN_SHIFT),
.JUMP_EQUAL_SHIFT 			(JUMP_EQUAL_SHIFT),
.JUMP_LESS_THAN_SHIFT 		(JUMP_LESS_THAN_SHIFT),
.JUMP_ENABLE_SHIFT          (INSTR_TYPE_SHIFT)	
) 
ControlUnitJump_dut 
(
 .instruction		(instruction),
 .zero_flag			(zero_flag),
 .negative_flag	    (negative_flag),
 .load_enable_PC	(load_enable_PC)
);

initial
begin
	$display("%d ns\tControl Unit Simulation Started",$time);  
	$monitor("%d ns, instruction = %b, zero_flag = %b, neg_flag = %b, load_enable %b",
	$time, instruction, zero_flag, negative_flag, load_enable_PC);
	
	//initial values
	instruction 	= 16'b0;
	zero_flag 		= 1'b0;
	negative_flag	= 1'b0;
	   
	#10;
	
	// TEST 1 - Jump Less Than when ALU result is negative
	instruction[JUMP_LESS_THAN_SHIFT] 	= 1'b1;  // jump_less_than_bit
	instruction[INSTR_TYPE_SHIFT]       = 1'b1; // jump enabled
	negative_flag 		                = 1'b1;
	zero_flag 			                = 1'b0;
	
	#10;
	
	if (load_enable_PC)
	begin
		$display("TEST 1: JLT + NEGATIVE = SUCCESS");
	end
	else
	begin
		$display("TEST 1: JLT + NEGATIVE = FAIL");
	end
	
	// TEST 2 - Jump Equal when ALU result is zero
	instruction 		= 16'b0;
	instruction[1] 	= 1'b1;  // jump_equal_bit
	instruction[15] 	= 1'b1; 
	negative_flag 		= 0;
	zero_flag 			= 1;
	
	#10;
	
	if (load_enable_PC)
	begin
		$display("TEST 2: JEQ + ZERO = PASS");
	end
	
	else
	begin
		$display("TEST 2: JEQ + ZERO = FAIL");
	end
		// TEST 3: Jump Greater Than (JGT) when ALU result is positive non-zero
		instruction = 16'b0;
		instruction[0] = 1'b1;  // jgt
		instruction[15] = 1'b1; // jump enabled
		zero_flag = 0;
		negative_flag = 0;
		#10;
		if (load_enable_PC)
			$display("TEST 3: JGT + POSITIVE = PASS");
		else
			$display("TEST 3: JGT + POSITIVE = FAIL");

		// TEST 4: Jump requested but condition not met (JEQ without zero)
		instruction = 16'b0;
		instruction[1] = 1'b1;  // jeq
		instruction[15] = 1'b1;
		zero_flag = 0;
		negative_flag = 0;
		#10;
		if (!load_enable_PC)
		begin
			$display("TEST 4: JEQ but NOT ZERO = PASS");
		end
		else
		begin
			$display("TEST 4: JEQ but NOT ZERO = FAIL");
		end

		// TEST 5: Jump enable not set → no jump should happen even if condition is met
		instruction = 16'b0;
		instruction[0] = 1'b1;  // jgt
		instruction[15] = 0;    // jump disabled
		zero_flag = 0;
		negative_flag = 0;
		#10;
		if (!load_enable_PC)
		begin
			$display("TEST 5: JUMP DISABLED = PASS");
		end
		else
		begin
			$display("TEST 5: JUMP DISABLED = FAIL");
		end
		
	$display("%t ns\tCUjump Simulation Finished", $time);
	$stop;
	end

endmodule