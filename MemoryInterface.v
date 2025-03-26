/*
 Memory Interface 
 ----------------------------
 By: Islam Mohamed
 For: University of Leeds
 Date: 26.03.2025
 
 Description
 ------------
 Memory Interfacing Block of 
 
 Chip Parameters 
 ------------
 WORD_SIZE: functions on positive clock edge
 ADDRESS_SIZE: Size of memory generated (2^ADDRESS_SIZE words will be generated)
 
 clock: functions on positive clock edge
 reset: clears all buffers
 
 write: sets if write data should be written to address
 write_data: data to write to register (if write bit enabled)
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
    input                    clock,
    input                    reset,
    
    // csr mappings
    input [ADDRESS_SIZE-1:0] address,
    input                    write,
    input [WORD_SIZE-1:0]    write_data,
    output [WORD_SIZE-1:0]   read_data
);

endmodule