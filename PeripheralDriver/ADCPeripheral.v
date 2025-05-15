/*
 Analog-to-Digital Converter Peripheral
 ---------------------------------------
 By: Ryan Jamal
 Date: 14.05.2025
 
 Description
 ------------
 Analog to digital converter interface
 
 Chip Parameters 
 ------------
 WORD_SIZE: width of ADC bus
*/


module ADCPeripheral
(
    input      [7:0] adc_input,
    output     [3:0] adc_binary_output
);

wire [2:0] encoder_binary_output;

PriorityEncoder8Bit priority_encoder_8bit
(
    .encoder_input(adc_input),
    .encoder_binary_output(encoder_binary_output)
);

// Scaling the output of the priority encoder to 4 bits
assign adc_binary_output =  (encoder_binary_output == 3'b000) ? 4'd0 :
                            (encoder_binary_output == 3'b001) ? 4'd2 :
                            (encoder_binary_output == 3'b010) ? 4'd4 :
                            (encoder_binary_output == 3'b011) ? 4'd6 :
                            (encoder_binary_output == 3'b100) ? 4'd8 :
                            (encoder_binary_output == 3'b101) ? 4'd10 :
                            (encoder_binary_output == 3'b110) ? 4'd12 :
                            (encoder_binary_output == 3'b111) ? 4'd15 :
                            4'd0; 

endmodule