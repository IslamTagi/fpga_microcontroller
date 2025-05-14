/*
 8-bit Priority Encoder
 ---------------------------------------
 By: Ryan Jamal
 Date: 14.05.2025
 
 Description
 ------------
 Outputs the index of the most signifant active bit of the 
 ADC input in 3-bit binary format
*/


module PriorityEncoder8Bit
(
    input      [7:0] encoder_input,
    output     [2:0] encoder_binary_output
);

// Priority encoder logic
assign encoder_binary_output = 
    (encoder_input[7] == 1'b1) ? 3'b111 :
    (encoder_input[6] == 1'b1) ? 3'b110 :
    (encoder_input[5] == 1'b1) ? 3'b101 :
    (encoder_input[4] == 1'b1) ? 3'b100 :
    (encoder_input[3] == 1'b1) ? 3'b011 :
    (encoder_input[2] == 1'b1) ? 3'b010 :
    (encoder_input[1] == 1'b1) ? 3'b001 :
    (encoder_input[0] == 1'b1) ? 3'b000 : 
    3'b000;

endmodule