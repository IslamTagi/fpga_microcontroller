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
 
 x: first input for computation to be performed on  (signed)
 y: second input for computation to be performed on (signed)
 zero_input: controls which inputs to set to zero (if bit enabled input will equate to 0)
 negate_input: controls which inputs to bitwise negate (if bit enabled input will equate to ~input)
 function_switch:
    - 1'b0 -> x & y (bitwise and inputs)
    - 1'b1 -> x + y (2's compliment addition)
 negate_output: performs bitwise negation of output (output = ~output)
 zero_flag: set if ALU output == 0
 negative_flag: set if ALU output < 0
 computed_output: computed output of ALU after evaluation(signed)
*/

module ArithmeticLogicUnit
#(
    parameter WORD_SIZE = 8
)
(
    //inputs
    input signed [WORD_SIZE-1:0]        x,
    input signed [WORD_SIZE-1:0]        y,
    
    //op-code
    input [1:0]                         zero_input,
    input [1:0]                         negate_input,
    input                               function_switch,
    input                               negate_output,
    
    //flags
    output                              zero_flag,
    output                              negative_flag,
    
    //ouputs
    output signed [WORD_SIZE-1:0]       computed_output
);

localparam X_INDEX = 0;
localparam Y_INDEX = 1;

// function switch options
localparam BITWISE_AND          = 1'b0;
localparam ADD_2S_COMPLIMENT    = 1'b1;

// carry intermediate x and y values
wire signed [WORD_SIZE-1:0] zeroed_outputs [1:0];   // post zero_input
wire signed [WORD_SIZE-1:0] negated_outputs [1:0];  // post negate_input
wire signed [WORD_SIZE-1:0] function_output;        // post function_switch
wire signed [WORD_SIZE-1:0] temp_output;            // for processing output flags


assign zeroed_outputs[X_INDEX] = x & {WORD_SIZE{~zero_input[X_INDEX]}};
assign zeroed_outputs[Y_INDEX] = y & {WORD_SIZE{~zero_input[Y_INDEX]}};

assign negated_outputs[X_INDEX] = negate_input[X_INDEX] ? ~zeroed_outputs[X_INDEX] : zeroed_outputs[X_INDEX];
assign negated_outputs[Y_INDEX] = negate_input[Y_INDEX] ? ~zeroed_outputs[Y_INDEX] : zeroed_outputs[Y_INDEX];

assign function_output =  ADD_2S_COMPLIMENT ? negated_outputs[X_INDEX] + negated_outputs[Y_INDEX] : negated_outputs[X_INDEX] & negated_outputs[Y_INDEX];
assign temp_output = negate_output ? ~function_output : function_output;

assign zero_flag = (0 == temp_output) ? 1'b1 : 1'b0;
assign negative_flag = (temp_output < 0) ? 1'b1 : 1'b0;
assign computed_output = temp_output;

endmodule