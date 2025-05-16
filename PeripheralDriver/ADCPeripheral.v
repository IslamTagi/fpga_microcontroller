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
    input      [15:0] adc_input,
    output     [3:0] adc_binary_output
);

PriorityEncoder16Bit priority_encoder_16bit
(
    .encoder_input(adc_input),
    .encoder_binary_output(adc_binary_output)
);

endmodule