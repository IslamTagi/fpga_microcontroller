/*
 Digital-to-Analog Converter Peripheral
 ---------------------------------------
 By: Ryan Jamal
 Date: 03.05.2025
 
 Description
 ------------
 Digital to analog converter interface
 
 Chip Parameters 
 ------------
 WORD_SIZE: width of prescale value
*/


module DACPeripheral
#(
    parameter WORD_SIZE = 8
)
(
    input      [WORD_SIZE-1:0] write_value,
    output     [WORD_SIZE-1:0] read_value
);

wire [WORD_SIZE-1:0] dac_buffer;

assign dac_buffer = write_value;
assign read_value = dac_buffer;

endmodule