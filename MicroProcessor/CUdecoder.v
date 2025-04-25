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
 - instruction          : Full instruction from ROM 
 - computed_output_ALU  : Output from ALU (used as inA if C-instruction thanks to MUX)
 - read_data_RAM        : Value from RAM
 - A_register           : Value from A register

Outputs:
--------
 - write_enable_RAM : Write-enable signal for Memory (if instruction writes to M)
 - loadD            : Load-enable signal for D-register
 - loadA            : Load-enable signal for A-register
 - inA              : Input to A-register (either ALUout or instruction)
 - out_to_ALU       : Input to ALU from MUX B (either A or inM)
*/

module CUdecoder
#(
    parameter INSTRUCTION_WIDTH = 16,
    parameter WORD_SIZE         = 16,
    
    // Instruction bit shift parameters
    parameter INSTR_TYPE_SHIFT  = 15, 
    parameter DEST_A_SHIFT      = 5,  
    parameter DEST_D_SHIFT      = 4,  
    parameter DEST_MEMORY_SHIFT = 3,  
    parameter A_BIT_SHIFT       = 12 
)
(
    input  [INSTRUCTION_WIDTH-1:0]  instruction,
    input  [WORD_SIZE-1:0]          computed_output_ALU,
    input  [WORD_SIZE-1:0]          read_data_RAM,
    input  [WORD_SIZE-1:0]          A_register,

    output                          write_enable_RAM,
    output                          loadD,
    output                          loadA,
    output [WORD_SIZE-1:0]          inA,
    output [WORD_SIZE-1:0]          out_to_ALU
);

//AND gates
    assign write_enable_RAM = instruction[INSTR_TYPE_SHIFT] & instruction[DEST_MEMORY_SHIFT];
    assign loadD  = instruction[INSTR_TYPE_SHIFT] & instruction[DEST_D_SHIFT];
    // "a bit” selects between the value in the A and M to be used in the ALU
    wire selAM = instruction[INSTR_TYPE_SHIFT] & instruction[A_BIT_SHIFT];
    
//OR gate
    assign loadA  = (~instruction[INSTR_TYPE_SHIFT]) | instruction[DEST_A_SHIFT]; 
    
//MUX
    assign inA = instruction[INSTR_TYPE_SHIFT] ? computed_output_ALU : instruction;
    assign out_to_ALU = selAM ? read_data_RAM : A_register;

endmodule