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

// parameters
localparam INSTRUCTION_WIDTH = 16;

// inputs
reg [INSTRUCTION_WIDTH-1:0] instruction;
reg zero_flag;
reg negative_flag;

// outputs
wire load_enable;

CUjump 
#(
 .INSTRUCTION_WIDTH(INSTRUCTION_WIDTH)
) 
CUjump_dut 
(
 .instruction		(instruction),
 .zero_flag			(zero_flag),
 .negative_flag	(negative_flag),
 .load_enable		(load_enable)
);
