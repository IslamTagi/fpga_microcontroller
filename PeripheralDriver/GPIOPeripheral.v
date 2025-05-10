/*
 General-Purpose-Input-Output Converter Peripheral
 ---------------------------------------
 By: Ryan Jamal
 Date: 03.05.2025
 
 Description
 ------------
 general purpose input/output interface
 
 Chip Parameters 
 ------------
 GPIO_SIZE: number of GPIO pins to be used
*/


module GPIOPeripheral
#(
    parameter GPIO_SIZE = 8
)
(
    input      [GPIO_SIZE-1:0] gpio_input,
    output     [GPIO_SIZE-1:0] gpio_output
);

wire [GPIO_SIZE-1:0] gpio_buffer;

assign gpio_buffer = gpio_input;
assign gpio_output = gpio_buffer;

endmodule