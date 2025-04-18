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

module CUjump_tb;

	// Parameters
	localparam INSTRUCTION_WIDTH = 16;
	
	// Inputs
	reg [INSTRUCTION_WIDTH-1:0] instruction;
	reg zero_flag;
	reg negative_flag;

	// Output
	wire load_enable;

	// DUT
	CUjump 
	#(
		.INSTRUCTION_WIDTH(INSTRUCTION_WIDTH)
	) CUjump_dut (
		.instruction	(instruction),
		.zero_flag		(zero_flag),
		.negative_flag	(negative_flag),
		.load_enable	(load_enable)
	);

	initial begin
		$display("%t ns\tCUjump Simulation Started", $time);
		$monitor("%t ns\tinstr = %b | zero_flag = %b | neg_flag = %b | ldjump = %b",
				 $time, instruction, zero_flag, negative_flag, load_enable);

		// Default values
		instruction = 16'b0;
		zero_flag = 0;
		negative_flag = 0;
		#10;

		// TEST 1: Jump Less Than (JLT) when ALU result is negative
		instruction[2] = 1'b1;  // jlt
		instruction[15] = 1'b1; //
