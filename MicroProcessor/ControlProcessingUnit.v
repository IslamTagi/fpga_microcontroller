/*
Control Processing Unit
----------------------------
By: Sergio Lopez Rubio
Date: 27.04.2025

Description
------------

Inputs:
--------
- clock         : System clock
- reset         : System reset
- instruction   : Current instruction from ROM
- read_data_ram : Data read from RAM

Outputs:
--------
- address_ram       : Address for RAM (from A-register)
- load_ram  : Write-enable signal for RAM
- write_data_ram    : Data to write to RAM (ALU output)
- address_rom       : Address from the PC to ROM (next instruction address)
 - */

module ControlProcessingUnit
#(
  
    parameter WORD_SIZE         = 16,
    parameter ROM_ADDRESS_SIZE  = 5,
    parameter RAM_ADDRESS_SIZE   = 5
)
(
    input clock,
    input reset,
    
    //ram and rom interfaz
    input [WORD_SIZE-1:0]           instruction,
    input [WORD_SIZE-1:0]           read_data_ram,
   
    
    output [RAM_ADDRESS_SIZE-1:0]   address_ram,
    output                          load_ram,
    output [WORD_SIZE-1:0]          write_data_ram,
    output [ROM_ADDRESS_SIZE-1:0]   address_rom,
    output                          pc_held,

    output [WORD_SIZE-1:0]          a_register_out,
    output [WORD_SIZE-1:0]          d_register_out,
    output [WORD_SIZE-1:0]          ram_register_out

);

    localparam JUMP_GREATER_THAN_SHIFT      = 0;
	localparam JUMP_EQUAL_SHIFT             = 1;
	localparam JUMP_LESS_THAN_SHIFT         = 2;
    localparam DEST_MEMORY_SHIFT            = 3; 
    localparam DEST_D_SHIFT                 = 4;  
    localparam DEST_A_SHIFT                 = 5;  
    localparam C_BIT_NEG_OUT_SHIFT          = 6;
    localparam C_BIT_FUNCTION_SHIFT         = 7;
    localparam C_BIT_NEG_Y_SHIFT            = 8;
    localparam C_BIT_ZERO_Y_SHIFT           = 9;
    localparam C_BIT_NEG_X_SHIFT            = 10;
    localparam C_BIT_ZERO_X_SHIFT           = 11;
    localparam AM_SELECT_SHIFT              = 12;
    localparam INSTR_TYPE_SHIFT             = 15;

    //ALU controller bits
    wire [1:0] zero_input       = {instruction[C_BIT_ZERO_Y_SHIFT], instruction[C_BIT_ZERO_X_SHIFT]};
    wire [1:0] negate_input     = {instruction[C_BIT_NEG_Y_SHIFT], instruction[C_BIT_NEG_X_SHIFT]};
    wire       function_switch  = instruction[C_BIT_FUNCTION_SHIFT];
    wire       negate_output    = instruction[C_BIT_NEG_OUT_SHIFT];
    
    //cu decoder outs
    wire                 load_a;
    wire                 load_d;
    wire [WORD_SIZE-1:0] in_a;
    wire [WORD_SIZE-1:0] alu_y;
    
    //registers outputs
    wire [WORD_SIZE-1:0] a_register;
    wire [WORD_SIZE-1:0] d_register;
    assign ram_register_out = read_data_ram[address_ram];
    assign a_register_out = a_register;
    assign d_register_out = d_register;
    
    //cu jump outputs and inputs
    wire load_pc;
    wire increment_pc;
    
    //alu
    wire zero_flag;
    wire negative_flag;
    wire [WORD_SIZE-1:0] alu_output;
    
    assign address_ram = a_register;
    assign write_data_ram = alu_output;
 
ControlUnitDecoder 
#(
    .WORD_SIZE          (WORD_SIZE),
    .INSTR_TYPE_SHIFT   (INSTR_TYPE_SHIFT), 
    .AM_SELECT_SHIFT    (AM_SELECT_SHIFT)
) 
ControlUnitDecoder_CPU
(
    .instruction        (instruction),
    .alu_output         (alu_output),
    .read_data_ram      (read_data_ram),
    .a_register         (a_register),
    .load_ram           (load_ram),
    .load_d             (load_d),
    .load_a             (load_a),
    .in_a               (in_a),
    .alu_y              (alu_y)
);

Registers 
#(
    .WORD_SIZE  (WORD_SIZE)
) 
Registers_CPU 
(
    .clock                  (clock),
    .reset                  (reset),
    .in_a                   (in_a),
    .load_a                 (load_a),
    .a_register             (a_register),
    .in_d                   (alu_output),
    .load_d                 (load_d),
    .d_register             (d_register)
);

ControlUnitJump
#(
    .JUMP_GREATER_THAN_SHIFT    (JUMP_GREATER_THAN_SHIFT),
    .JUMP_EQUAL_SHIFT           (JUMP_EQUAL_SHIFT),
    .JUMP_LESS_THAN_SHIFT       (JUMP_LESS_THAN_SHIFT),
    .JUMP_ENABLE_SHIFT          (INSTR_TYPE_SHIFT)
) 
ControlUnitJump_CPU 
(
    .instruction    (instruction),
    .zero_flag      (zero_flag),
    .negative_flag  (negative_flag),
    .load_pc        (load_pc),
    .increment_pc   (increment_pc)
);

ProgramCounter 
#(
   .ADDRESS_SIZE  (ROM_ADDRESS_SIZE)
)
ProgramCounter_CPU
(
   .clock               (clock),
   .reset               (reset),
   .increment_enable    (increment_pc),
   .load_pc             (load_pc),
   .load_value          (a_register),
   .address             (address_rom),
   .pc_held             (pc_held)
);

ArithmeticLogicUnit 
#(
    .WORD_SIZE  (WORD_SIZE)
) 
ALU_inst 
(
    .x                  (d_register), 
    .y                  (alu_y),
    .zero_input         (zero_input),
    .negate_input       (negate_input),
    .function_switch    (function_switch),
    .negate_output      (negate_output),
    .zero_flag          (zero_flag),
    .negative_flag      (negative_flag),
    .computed_output    (alu_output)
);
    

endmodule