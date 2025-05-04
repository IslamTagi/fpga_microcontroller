/*
CPU MicroProcessor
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
- read_data_RAM : Data read from RAM

Outputs:
--------
- address_RAM       : Address for RAM (from A-register)
- write_enable_RAM  : Write-enable signal for RAM
- write_data_RAM    : Data to write to RAM (ALU output)
- address_ROM       : Address from the PC to ROM (next instruction address)
 - */

module MicroProcessor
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
    input [WORD_SIZE-1:0]           read_data_RAM,
   
    
    output [RAM_ADDRESS_SIZE-1:0]   address_RAM,
    output                          write_enable_RAM,
    output [WORD_SIZE-1:0]          write_data_RAM,
    output [ROM_ADDRESS_SIZE-1:0]   address_ROM,
    output                          pc_held
);

    localparam JUMP_GREATER_THAN_SHIFT 	    = 0;
	localparam JUMP_EQUAL_SHIFT 			= 1;
	localparam JUMP_LESS_THAN_SHIFT 		= 2;
    localparam DEST_MEMORY_SHIFT            = 3; 
    localparam DEST_D_SHIFT                 = 4;  
    localparam DEST_A_SHIFT                 = 5;  
    localparam C_BIT_NEG_OUT_SHIFT 		    = 6;
    localparam C_BIT_FUNCTION_SHIFT 		= 7;
    localparam C_BIT_NEG_Y_SHIFT 		    = 8;
    localparam C_BIT_ZERO_Y_SHIFT 		    = 9;
    localparam C_BIT_NEG_X_SHIFT 		    = 10;
    localparam C_BIT_ZERO_X_SHIFT 		    = 11;
    localparam A_BIT_SHIFT                  = 12;
    localparam INSTR_TYPE_SHIFT 		    = 15;

    //ALU controller bits
    wire [1:0] zero_input       = {instruction[C_BIT_ZERO_X_SHIFT], instruction[C_BIT_ZERO_Y_SHIFT]};
    wire [1:0] negate_input     = {instruction[C_BIT_NEG_X_SHIFT], instruction[C_BIT_NEG_Y_SHIFT]};
    wire       function_switch  = instruction[C_BIT_FUNCTION_SHIFT];
    wire       negate_output    = instruction[C_BIT_NEG_OUT_SHIFT];

    
    //cu decoder outs
    wire                 loadA;
    wire                 loadD;
    wire [WORD_SIZE-1:0] inA;
    wire [WORD_SIZE-1:0] out_to_ALU;
    
    //registers outputs
    wire [WORD_SIZE-1:0] D_register;
    wire [WORD_SIZE-1:0] A_register;
    
    //cu jump outputs and inputs
    wire load_enable_PC;
    
    wire increment_enable;
    
    //alu
    wire zero_flag;
    wire negative_flag;
    wire [WORD_SIZE-1:0] computed_output_ALU;
    
    assign increment_enable = 1'b1;
    assign address_RAM = A_register[RAM_ADDRESS_SIZE-1:0];
    assign write_data_RAM = computed_output_ALU;

    
ControlUnitDecoder 
#(
    .WORD_SIZE          (WORD_SIZE),

    .INSTR_TYPE_SHIFT   (INSTR_TYPE_SHIFT), 
    .DEST_A_SHIFT       (DEST_A_SHIFT),  
    .DEST_D_SHIFT       (DEST_D_SHIFT),  
    .DEST_MEMORY_SHIFT  (DEST_MEMORY_SHIFT),  
    .A_BIT_SHIFT        (A_BIT_SHIFT)
) 
ControlUnitDecoder_CPU
(
    .instruction            (instruction),
    .computed_output_ALU    (computed_output_ALU),
    .read_data_RAM          (read_data_RAM),
    .A_register             (A_register),
    .write_enable_RAM       (write_enable_RAM),
    .loadD                  (loadD),
    .loadA                  (loadA),
    .inA                    (inA),
    .out_to_ALU             (out_to_ALU)
);

Registers 
#(
    .WORD_SIZE  (WORD_SIZE)
) 
Registers_CPU 
(
    .clock                  (clock),
    .reset                  (reset),
    .inA                    (inA),
    .loadA                  (loadA),
    .A_register             (A_register),
    .computed_output_ALU    (computed_output_ALU),
    .loadD                  (loadD),
    .D_register             (D_register)
);



ControlUnitJump
#(
    .JUMP_GREATER_THAN_SHIFT    (JUMP_GREATER_THAN_SHIFT),
	.JUMP_EQUAL_SHIFT 			(JUMP_EQUAL_SHIFT),
	.JUMP_LESS_THAN_SHIFT 		(JUMP_LESS_THAN_SHIFT),
	.JUMP_ENABLE_SHIFT          (INSTR_TYPE_SHIFT)		
) 
ControlUnitJump_CPU 
(
    .instruction    (instruction),
    .zero_flag      (zero_flag),
    .negative_flag  (negative_flag),
    .load_enable_PC (load_enable_PC)
);

ProgramCounter 
#(
   .ADDRESS_SIZE  (ROM_ADDRESS_SIZE)
)
ProgramCounter_CPU
(
   .clock         	    (clock),
   .reset         	    (reset),
   .increment_enable    (increment_enable),
   .load_enable_PC      (load_enable_PC),
   .load_value    	    (A_register[ROM_ADDRESS_SIZE-1:0]), //only the lower bits if the Areg value is an A instruction
   .address       	    (address_ROM),
   .pc_held             (pc_held)
);

ArithmeticLogicUnit 
#(
    .WORD_SIZE  (WORD_SIZE)
) 
ALU_inst 
(
    .x                  (D_register), 
    .y                  (out_to_ALU),
    .zero_input         (zero_input),
    .negate_input       (negate_input),
    .function_switch    (function_switch),
    .negate_output      (negate_output),
    .zero_flag          (zero_flag),
    .negative_flag      (negative_flag),
    .computed_output    (computed_output_ALU)
);
    

endmodule