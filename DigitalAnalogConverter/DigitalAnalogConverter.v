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

    parameter           WIDTH = 8

)
(
    input                     clock,
    input                     reset,
    input       [WIDTH-1:0]   set_level,
    output      [WIDTH-1:0]   current_level

)







endmodule