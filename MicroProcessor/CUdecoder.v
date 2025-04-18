/*
 CUdecoder
 ----------------------------
 By: Sergio Lopez Rubio
 Date: 18.04.2025
 
 Description
 ------------

 
 Chip Parameters 
 ------------

*/

module CUdecoder
#(
	parameter INSTR_WIDTH 		= 16,
	parameter JGT_SHIFT 			= 0,
	parameter JEQ_SHIFT 			= 1,
	parameter JLT_SHIFT 			= 2,
	parameter JMP_ENABLE_SHIFT = 15

)
(  
    input [INSTR_WIDTH-1:0] 	instr,
    input 							zero_flag,
    input 							negative_flag,
    output 							ldjump
);

// posnot0_flag from ALU (positive and not zero)
wire positive_non_0_flag = ~zero_flag & ~negative_flag;


endmodule
