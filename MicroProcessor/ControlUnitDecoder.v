/*
ControlUnitDecoder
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
 - alu_output  : Output from ALU (used as in_a if C-instruction thanks to MUX)
 - read_data_ram        : Value from RAM
 - a_register           : Value from A register

Outputs:
--------
 - load_ram : Write-enable signal for Memory (if instruction writes to M)
 - load_d           : Load-enable signal for D-register
 - load_a           : Load-enable signal for A-register
 - input_a          : Input to A-register (either ALUout or instruction)
 - alu_y       : Input to ALU from MUX B (either A or inM)
*/

module ControlUnitDecoder
#(
    parameter WORD_SIZE         = 16,
    
    // Instruction bit shift parameters
    parameter INSTR_TYPE_SHIFT  = 15, 
    parameter DEST_SHIFT        = 3,  
    parameter AM_SELECT_SHIFT   = 12 
)
(
    input  [WORD_SIZE-1:0]  instruction,
    input  [WORD_SIZE-1:0]  alu_output,
    input  [WORD_SIZE-1:0]  read_data_ram,
    input  [WORD_SIZE-1:0]  a_register,

    output                  load_ram,
    output                  load_d,
    output                  load_a,
    output [WORD_SIZE-1:0]  in_a,
    output [WORD_SIZE-1:0]  alu_y
);

localparam DEST_SHIFT_BASE      = DEST_SHIFT;
localparam DEST_RAM_SHIFT       = DEST_SHIFT_BASE;
localparam DEST_D_SHIFT         = DEST_RAM_SHIFT+1;
localparam DEST_A_SHIFT         = DEST_D_SHIFT+1;

//AND gates
assign load_ram     = instruction[INSTR_TYPE_SHIFT]     & instruction[DEST_RAM_SHIFT];
assign load_d       = instruction[INSTR_TYPE_SHIFT]     & instruction[DEST_D_SHIFT]; 
assign load_a       = (~instruction[INSTR_TYPE_SHIFT])  | (instruction[INSTR_TYPE_SHIFT] & instruction[DEST_A_SHIFT]); 

// "a bit” selects between the value in the A and M to be used in the ALU
wire select_a_ram       = instruction[INSTR_TYPE_SHIFT] & instruction[AM_SELECT_SHIFT]; // select between a or ram for y input
//OR gate
    
//MUX
assign in_a = instruction[INSTR_TYPE_SHIFT] ? alu_output : instruction;
assign alu_y = select_a_ram ? read_data_ram : a_register;

endmodule