/*
 Arithmetic Logic Unit 
 ----------------------------
 By: Islam Mohamed
 Date: 03.04.2025
 
 Description
 ------------
 Block in charge of performing arithmetic and logical computations (addition, subtraction etc...)
 
 Chip Parameters 
 ------------
 WORD_SIZE: functions on positive clock edge
 
 x: first input for computation to be performed on
 y: second input for computation to be performed on
 zero_input: controls which inputs to set to zero (if bit enabled input will equate to 0)
 negate_input: controls which inputs to bitwise negate (if bit enabled input will equate to ~input)
 function_switch:
    - 1'b0 -> x & y (bitwise and inputs)
    - 1'b1 -> x + y (2's compliment addition)
 negate_output: performs bitwise negation of output (output = ~output)
 computed_output: computed output of ALU after evaluation
 zero_flag: set if ALU output == 0
 negative_flag: set if ALU output < 0
  
*/

module ArithmeticLogicUnit
#(
    parameter WORD_SIZE = 8
)
(
    //inputs
    input [WORD_SIZE-1:0]   x,
    input [WORD_SIZE-1:0]   y,
    
    //op-code
    input [1:0]             zero_input,
    input [1:0]             negate_input,
    input                   function_switch,
    input                   negate_output,
    
    //flags
    output                  zero_flag,
    output                  negative_flag,
    
    //ouputs
    output [WORD_SIZE-1:0]  computed_output
);

localparam X_INDEX = 0;
localparam Y_INDEX = 1;


endmodule