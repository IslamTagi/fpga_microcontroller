/*
CUdecoder
----------------------------
By: Sergio Lopez Rubio
Date: 18.04.2025

Description
------------
Control Unit Decoder for the CPU.
This module generates control signals from a 16-bit instruction:
 - Generates control signals for writing to memory, loading registers A and D.
 - Generates MUX selection signals for ALU input.

Inputs:
--------
 - instruction  : Full instruction from ROM 
 - ALUout       : Output from ALU (used as inA if C-instruction)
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
