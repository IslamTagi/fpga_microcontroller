/*
 16-bit Priority Encoder
 ---------------------------------------
 By: Ryan Jamal
 Date: 15.05.2025
 
 Description
 ------------
 Outputs the index of the most signifant active bit of the 
 ADC input in 4-bit binary format
*/


module PriorityEncoder16Bit
(
    input      [15:0] encoder_input,
    output     [3:0] encoder_binary_output
);

// Priority encoder logic
assign encoder_binary_output = 
    (encoder_input[15] == 1'b1) ? 4'b1111 :
    (encoder_input[14] == 1'b1) ? 4'b1110 :
    (encoder_input[13] == 1'b1) ? 4'b1101 :
    (encoder_input[12] == 1'b1) ? 4'b1100 :
    (encoder_input[11] == 1'b1) ? 4'b1011 :
    (encoder_input[10] == 1'b1) ? 4'b1010 :
    (encoder_input[9]  == 1'b1) ? 4'b1001 :
    (encoder_input[8]  == 1'b1) ? 4'b1000 :
    (encoder_input[7]  == 1'b1) ? 4'b0111 :
    (encoder_input[6]  == 1'b1) ? 4'b0110 :
    (encoder_input[5]  == 1'b1) ? 4'b0101 :
    (encoder_input[4]  == 1'b1) ? 4'b0100 :
    (encoder_input[3]  == 1'b1) ? 4'b0011 :
    (encoder_input[2]  == 1'b1) ? 4'b0010 :
    (encoder_input[1]  == 1'b1) ? 4'b0001 :
    (encoder_input[0]  == 1'b1) ? 4'b0000 :
    4'b0000;

endmodule