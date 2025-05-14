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
#(
    parameter INPUT_SIZE = 8,
    parameter OUTPUT_SIZE = 4
)
(
    input      [INPUT_SIZE-1:0]  adc_input,
    output     [OUTPUT_SIZE-1:0] adc_binary_output
);

endmodule