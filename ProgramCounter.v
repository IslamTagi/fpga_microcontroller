/*
 Program Counter
 ----------------------------
 By: Sergio Lopez Rubio
 Date: 11.04.2025
 
 Description
 ------------
 Block in charge of storing the address of the next instrucion, it has 3 control bits, 
 increment out(t) = out(t-1)+1, 
 load out(t) = in(t-1),
 reset out(t) = 0
 
 Chip Parameters 
 ------------
 WORD_SIZE: functions on positive clock edge
 
 x: first input for computation to be performed on  (signed)
 y: second input for computation to be performed on (signed)
 zero_input: controls which inputs to set to zero (if bit enabled input will equate to 0)
 negate_input: controls which inputs to bitwise negate (if bit enabled input will equate to ~input)
 function_switch:
    - 1'b0 -> x & y (bitwise and inputs)
    - 1'b1 -> x + y (2's compliment addition)
 negate_output: performs bitwise negation of output (output = ~output)
 zero_flag: set if ALU output == 0
 negative_flag: set if ALU output < 0
 computed_output: computed output of ALU after evaluation(signed)
*/

module ProgramCounter
#(
	parameter   ADDRESS_SIZE = 3
	
)
(  
    // sequential parameters
    input                    	 clock,
    input                    	 reset,
	 input 							 increment,
	 input							 load, 			//address to jump to
	 input	[ADDRESS_SIZE-1:0] load_value,
    
    // memory mappings
	 output reg [ADDRESS_SIZE-1:0] address
);

wire [ADDRESS_SIZE-1:0] counter_output;
//assign counter_output = address + 1;


// CounterNBit #(
//	  .WIDTH(ADDRESS_SIZE),
//	  .INCREMENT(1)
// ) pc_counter (
//	  .clock(clock),
//	  .reset(reset),
//	  .enable(increment & ~load),    // Only enable if not jumping
//	  .count_value(counter_output)
// );


always @ (posedge clock)
begin

	if (reset)
	begin
		address <= 0;
	end
	
	else if (load)
	begin
		address <= load_value;
	end
	
	else if (increment)
	begin
		address <= address+1;
	end
	
	else
	begin
		address <= address;
	end
end

endmodule

