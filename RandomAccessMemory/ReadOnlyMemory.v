/*
 Read Only Memory
 ----------------------------
 By: 
 Date: 
 
 Description
 ------------
ROM
 
 Chip Parameters 
 ------------
 WORD_SIZE: functions on positive clock edge
 ADDRESS_SIZE: Size of memory generated (2^ADDRESS_SIZE words will be generated)
 
 clock: functions on positive clock edge
 address: register to access for read/write
 read_data: data being returned from register
 
*/
 
module ReadOnlyMemory
#(
   parameter   WORD_SIZE = 8,
   parameter   ADDRESS_SIZE = 3
)
(  
    // sequential parameters
    input                       clock,
    
    // memory mappings
    input [ADDRESS_SIZE-1:0]    address,
    output reg [WORD_SIZE-1:0]  read_data
);

// define register array 
reg [WORD_SIZE-1:0] memory_block [0:(1<<ADDRESS_SIZE)-1]; // shift to allow for 2^ADDRESS_SIZE register blocks
integer i;

initial
begin
    // $readmemh("programs/blinky.txt",memory_block);

    memory_block[0] = { {(WORD_SIZE-16){1'b0}}, 16'h0080 };
    memory_block[1] = { {(WORD_SIZE-16){1'b0}}, 16'hEC10 };
    memory_block[2] = { {(WORD_SIZE-16){1'b0}}, 16'h000A };
    memory_block[3] = { {(WORD_SIZE-16){1'b0}}, 16'hE308 };
end

always @ (posedge clock)
begin
    begin
        read_data = memory_block[address];
    end
end

endmodule