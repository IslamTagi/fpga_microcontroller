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
   input signed[WORD_SIZE-1:0]      in_a,
   input                            load_a,
    
   output reg [WORD_SIZE-1:0]       a_register,

   // D-register
   input signed [WORD_SIZE-1:0]     in_d,
   input                            load_d,
    
    output reg [WORD_SIZE-1:0]      d_register
);

always @ (posedge clock) 
begin
    // A-register 
    a_register <= reset ? 0 : (load_a ? in_a : a_register);
    
    // D-register 
    d_register  <= reset ? 0 : (load_d ? in_d : d_register);
end

endmodule