/*
 Memory Interface 
 ----------------------------
 By: Islam Mohamed
 Date: 26.03.2025
 
 Description
 ------------
 Memory Interfacing Block
 
 Chip Parameters 
 ------------
 WORD_SIZE: functions on positive clock edge
 ADDRESS_SIZE: Size of memory generated (2^ADDRESS_SIZE words will be generated)
 
 clock: functions on positive clock edge
 reset: clears all buffers
 write_enable: sets if write data should be written to address
 write_data: data to write to register (if write_enable bit set)
 address: register to access for read/write
 read_data: data being returned from register
 
*/
 
module MemoryInterface
#(
   parameter   WORD_SIZE = 8,
   parameter   ADDRESS_SIZE = 3
)
(  
    // sequential parameters
    input                       clock,
    input                       reset,
    
    // memory mappings
    input [ADDRESS_SIZE-1:0]    address,
    input                       write_enable,
    input [WORD_SIZE-1:0]       write_data,
    output reg [WORD_SIZE-1:0]  read_data
);

// define register array 
reg [WORD_SIZE-1:0] memory_block [0:(1<<ADDRESS_SIZE)-1]; // shift to allow for 2^ADDRESS_SIZE register blocks
integer i;

always @ (posedge clock)
begin
    if (1'b1 == reset)
    begin
        for(i=0; i< (1<<ADDRESS_SIZE)-1; i=i+1)
        begin
            memory_block[i] <= {WORD_SIZE{1'b0}};
        end
        read_data <= {WORD_SIZE{1'b0}};
    end
    else
    begin
        if (1'b1 == write_enable)
        begin
            memory_block[address] = write_data;
        end
        read_data <= memory_block[address];
    end
end

endmodule