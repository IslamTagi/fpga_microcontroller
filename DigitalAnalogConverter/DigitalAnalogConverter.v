/*
 Digital to Analog Converter
 ----------------------------
 By: Ryan Jamal
 Date: 30.04.2025
 
 Description
 ------------
 Digital to analog converter circuit,
 designed to be connected to a corresponding external circuit
 
 
 Chip Parameters 
 ------------

 
*/

module DigitalAnalogConverter
#(

    parameter           WIDTH = 4

)
(
    input                     clock,
    input                     reset,
    input                     write_enable,
    input       [WIDTH-1:0]   set_level,
    output      [WIDTH-1:0]   current_level
);


wire  [WIDTH-1:0] internal_current_level;

MemoryInterface
#(
    .WORD_SIZE      (WIDTH),
    .ADDRESS_SIZE   (1)
)
InternalRegister
(
    .clock          (clock),
    .reset          (reset),
    .address        (0),
    .write_enable   (write_enable),
    .write_data     (set_level),
    .read_data      (current_level)
);


endmodule