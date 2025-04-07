/*
 Random Access Memory
 ----------------------------
 By: Ryan Jamal
 Date: 07.04.2025
 
 Description
 ------------
 Random access memory (RAM) chip
 
 Chip Parameters 
 ------------
 WORD_SIZE: Yhe width of the RAM in bits
 {SECTION}_ADDRESS_SIZE: Size of memory generated (2^ADDRESS_SIZE words will be generated)
 
 clock: functions on positive clock edge
 reset: clears all buffers
 write_enable: sets if write data should be written to address
 write_data: data to write to register (if write_enable bit set)
 address: register to access for read/write
 read_data: data being returned from register
 
*/

module RandomAccessMemory 
#(
   parameter   WORD_SIZE                    = 8,
   parameter   INTERNAL_STATE_ADDRESS_SIZE  = 3,
   parameter   GENERAL_MEMORY_ADDRESS_SIZE  = 3,
   parameter   PERIPHERALS_ADDRESS_SIZE     = 3
) 
(
    //  sequential parameters
    input clock,
    input reset,
    
    // memory mappings
    input [ADDRESS_SIZE-1:0]    address,
    input                       write_enable,
    input [WORD_SIZE-1:0]       write_data,
    output reg [WORD_SIZE-1:0]  read_data
);



endmodule
