/*
 Control Unit jump
 ----------------------------
 By: Sergio Lopez Rubio
 Date: 18.04.2025
 
 Description
 ------------

 
 Chip Parameters 
 ------------

*/

module CUjump
#(
	parameter INSTRUCTION_WIDTH 	    = 16,
	parameter JUMP_GREATER_THAN_SHIFT 	= 0,
	parameter JUMP_EQUAL_SHIFT 			= 1,
	parameter JUMP_LESS_THAN_SHIFT 		= 2,
	parameter JUMP_ENABLE_SHIFT 		= 15

)
(  
    input [INSTRUCTION_WIDTH-1:0] 	instruction,
    input 							zero_flag,
    input 							negative_flag,
    output 							load_enable_PC
);

    // posnot0_flag from ALU (positive and not zero)
    wire positive_non_0_flag = ~zero_flag & ~negative_flag;

    // Jump bits
    wire jump_greater_than_bit = instruction[JUMP_GREATER_THAN_SHIFT];
    wire jump_equal_bit 			= instruction[JUMP_EQUAL_SHIFT];
    wire jump_less_than_bit 	= instruction[JUMP_LESS_THAN_SHIFT];
    wire jump_enable 				= instruction[JUMP_ENABLE_SHIFT];


    // AND gates to obtain the above flags
    wire j_greater = instruction[0] & instruction[INSTRUCTION_WIDTH - 1];
    wire j_equal 	= instruction[1] & instruction[INSTRUCTION_WIDTH - 1];
    wire j_lower 	= instruction[2] & instruction[INSTRUCTION_WIDTH - 1];

    // AND them with the flags from the ALU, negative, zero and non-zero positive
    wire load_jump1 = j_lower & negative_flag;
    wire load_jump2 = j_equal & zero_flag;
    wire load_jump3 = j_greater & positive_non_0_flag;

    // Final jump decision
    assign load_enable = load_jump1 | load_jump2 | load_jump3;

endmodule

