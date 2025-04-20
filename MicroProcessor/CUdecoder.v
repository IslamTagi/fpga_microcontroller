/*
CUdecoder
----------------------------
By: Sergio Lopez Rubio
Date: 18.04.2025

Description
------------
Control Unit Decoder for the CPU.
This module generates control signals from a 16-bit instruction:
 - Generates control signals for writing to memory, loading register A
 - Generates MUX selection signals for ALU input.

Inputs:
--------
 - instruction  : Full instruction from ROM 
 - ALUout       : Output from ALU (used as inA if C-instruction thanks to MUX)
 - inM          : Value from RAM
 - A            : Value from A register

Outputs:
--------
 - writeM       : Write-enable signal for Memory (if instruction writes to M)
 - loadD        : Load-enable signal for D-register
 - loadA        : Load-enable signal for A-register
 - inA          : Input to A-register (either ALUout or instruction)
 - inB          : Input to ALU from MUX B (either A or inM)
*/

//module CUdecoder
//#(
//    parameter INSTRUCTION_WIDTH = 16,
//    parameter WORD_SIZE = 16
//)
//(
//    input  [INSTRUCTION_WIDTH-1:0] instruction,
//    input  [WORD_SIZE-1:0] ALUout,
//    input  [WORD_SIZE-1:0] inM,
//    input  [WORD_SIZE-1:0] A,
//
//    output writeM,
//    output loadD,
//    output loadA,
//    output [WORD_SIZE-1:0] inA,
//    output [WORD_SIZE-1:0] inB
//);
