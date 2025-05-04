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

module ControlUnitJump
#(
    parameter WORD_SIZE                 = 16,
    parameter JUMP_GREATER_THAN_SHIFT   = 0,
    parameter JUMP_EQUAL_SHIFT          = 1,
    parameter JUMP_LESS_THAN_SHIFT      = 2,
    parameter JUMP_ENABLE_SHIFT         = 15

)
(  
    input [WORD_SIZE-1:0]   instruction,
    input                   zero_flag,
    input                   negative_flag,
    output                  load_pc,
    output                  increment_pc
);

    // posnot0_flag from ALU (positive and not zero)
    wire positive_non_0_flag = ~(zero_flag | negative_flag);

    // AND gates to obtain the above flags
    wire j_greater  = instruction[JUMP_GREATER_THAN_SHIFT]  & positive_non_0_flag;
    wire j_equal    = instruction[JUMP_EQUAL_SHIFT]         & zero_flag;
    wire j_lower    = instruction[JUMP_LESS_THAN_SHIFT]     & negative_flag;

    // Final jump decision
    assign load_pc = (j_greater | j_equal | j_lower) & instruction[JUMP_ENABLE_SHIFT];
    assign increment_pc = ~load_pc;

endmodule

