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

// Priority Encoder Logic
assign encoder_binary_output[0] = |{encoder_input[7], encoder_input[5], encoder_input[3], encoder_input[1]};
assign encoder_binary_output[1] = |{encoder_input[7], encoder_input[6], encoder_input[3], encoder_input[2]};
assign encoder_binary_output[2] = |{encoder_input[7], encoder_input[6], encoder_input[5], encoder_input[4]};

endmodule