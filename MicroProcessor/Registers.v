/*
Registers Module
----------------------------
By: Sergio Lopez Rubio
Date: 18.04.2025

Description
------------
Simple register module with:
- A-register: Holds address data from CU
- D-register: Holds computation data from ALU

Chip Parameters 
------------
WORD_SIZE: Bit-width of each register
*/

module Registers
#(
   parameter WORD_SIZE = 8
)
(
   input                            clock,
   input                            reset,

   // A-register 
   input signed[WORD_SIZE-1:0]      inA,
   input                            loadA,
    
   output reg [WORD_SIZE-1:0]       A_register,

   // D-register
   input signed [WORD_SIZE-1:0]     computed_output_ALU,
   input                            loadD,
    
    output reg [WORD_SIZE-1:0]      D_register
);

always @(posedge clock) 
begin
    // A-register 
    A_register <= reset ? 0 : (loadA ? inA : A_register);
    
    // D-register 
    D_register  <= reset ? 0 : (loadD ? computed_output_ALU : D_register);
end

endmodule