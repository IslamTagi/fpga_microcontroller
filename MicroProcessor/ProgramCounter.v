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
ADDRESS_SIZE: Bit width of the address register (number of bits to represent memory addresses). 
 
clock: functions on positive clock edge
reset: clears all buffers
increment: If high and load is low, increments address by 1.
load: If high, loads the address from load_value.
load_value: The value to be loaded into the PC when load is enabled.
address: address of next ROM instruction
pc_held: flag showing if ROM is stalled at location due to PC error
*/

module ProgramCounter
#(
    parameter   ADDRESS_SIZE = 3
    
)
(  
    // sequential parameters
    input                    	    clock,
    input                           reset,
    input 						    increment_enable,
    input						    load_pc, 
    input [ADDRESS_SIZE-1:0]        load_value,
    
    // memory mappings
     output reg [ADDRESS_SIZE-1:0]  address,
     output reg                     pc_held
);


always @ (posedge clock)
begin
    pc_held <= 1'b0;
    
    if (1'b1 == reset)
    begin
        address <= 0;
        pc_held <= 1'b0;
    end
    else
    begin

        if (1'b1 == load_pc)
        begin
            address <= load_value;
        end

        else if (1'b1 == increment_enable)
        begin
            if({ADDRESS_SIZE{1'b1}} != address)
            begin
                address <= address + 1'b1;
            end
        end

        else
        begin
            pc_held <= 1'b1;
        end
    end
    
    
end

endmodule

