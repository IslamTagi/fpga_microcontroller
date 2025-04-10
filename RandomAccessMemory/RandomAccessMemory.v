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

//Calculates ceil(log2(x))
`define CLOG2(x) \
    (x <= 2) ? 1 : \
    (x <= 4) ? 2 : \
    (x <= 8) ? 3 : \
    (x <= 16) ? 4 : \
    (x <= 32) ? 5 : \
    (x <= 64) ? 6 : \
    (x <= 128) ? 7 : \
    (x <= 256) ? 8 : \
    (x <= 512) ? 9 : \
    (x <= 1024) ? 10 : \
    (x <= 2048) ? 11 : \
    (x <= 4096) ? 12 : \
    (x <= 8192) ? 13 : \
    (x <= 16384) ? 14 : \
    (x <= 32768) ? 15 : \
    (x <= 65536) ? 16 : \
    (x <= 131072) ? 17 : \
    (x <= 262144) ? 18 : \
    (x <= 524288) ? 19 : \
    (x <= 1048576) ? 20 : \
    (x <= 2097152) ? 21 : \
    (x <= 4194304) ? 22 : \
    (x <= 8388608) ? 23 : \
    (x <= 16777216) ? 24 : \
    -1

module RandomAccessMemory
#(
    parameter   WORD_SIZE                     = 8,
    parameter   INTERNAL_STATE_ADDRESS_SIZE   = 3,
    parameter   GENERAL_MEMORY_ADDRESS_SIZE   = 3,
    parameter   PERIPHERALS_ADDRESS_SIZE      = 3,
    parameter   TOTAL_ADDRESS_SIZE =  `CLOG2(2**INTERNAL_STATE_ADDRESS_SIZE + 
                                             2**GENERAL_MEMORY_ADDRESS_SIZE + 
                                             2**PERIPHERALS_ADDRESS_SIZE)
) 
(
    //  sequential parameters
    input clock,
    input reset,

    // memory mappings
    input [TOTAL_ADDRESS_SIZE-1:0]    address,
    input                             write_enable,
    input [WORD_SIZE-1:0]             write_data,
    output reg [WORD_SIZE-1:0]        read_data,
    output                            overflow_flag_out
);

//  local parameters

localparam PARTITION_1_SIZE         = 2**INTERNAL_STATE_ADDRESS_SIZE;
localparam PARTITION_2_SIZE         = 2**GENERAL_MEMORY_ADDRESS_SIZE;
localparam PARTITION_3_SIZE         = 2**PERIPHERALS_ADDRESS_SIZE;
localparam FULL_MEMORY_SIZE         = PARTITION_1_SIZE + PARTITION_2_SIZE + PARTITION_3_SIZE;                       
                         

//  registers and wires for internal wiring
reg  [2:0]                      partition_selector;
reg  [TOTAL_ADDRESS_SIZE-1:0]   routed_address;
wire [WORD_SIZE-1:0]            read_outputs [2:0];

wire write_internal   = (address < PARTITION_1_SIZE) && write_enable;
wire write_general    = (address >= PARTITION_1_SIZE) && 
                        (address < (PARTITION_1_SIZE + PARTITION_2_SIZE)) && write_enable;
wire write_peripheral = (address >= (PARTITION_1_SIZE + PARTITION_2_SIZE)) &&
                        (address < FULL_MEMORY_SIZE) && write_enable;


//  instantiation of internal state memory
MemoryInterface
#(
    .WORD_SIZE      (WORD_SIZE),
    .ADDRESS_SIZE   (INTERNAL_STATE_ADDRESS_SIZE)
) 
InternalStateMemory
(
    .clock          (clock),
    .reset          (reset),
    .address        (routed_address[INTERNAL_STATE_ADDRESS_SIZE-1:0]),
    .write_enable   (write_internal),
    .write_data     (write_data),
    .read_data      (read_outputs[0])
);


//  instantiation of general memory
MemoryInterface
#(
    .WORD_SIZE      (WORD_SIZE),
    .ADDRESS_SIZE   (GENERAL_MEMORY_ADDRESS_SIZE)
) 
GeneralMemory
(
    .clock          (clock),
    .reset          (reset),
    .address        (routed_address[GENERAL_MEMORY_ADDRESS_SIZE-1:0]),
    .write_enable   (write_general),
    .write_data     (write_data),
    .read_data      (read_outputs[1])
);



//  instantiation of peripheral memory
MemoryInterface
#(
    .WORD_SIZE      (WORD_SIZE),
    .ADDRESS_SIZE   (PERIPHERALS_ADDRESS_SIZE)
) 
PeripheralMemory
(
    .clock          (clock),
    .reset          (reset),
    .address        (routed_address[PERIPHERALS_ADDRESS_SIZE-1:0]),
    .write_enable   (write_peripheral),
    .write_data     (write_data),
    .read_data      (read_outputs[2])
);

integer i;

always @ *
begin

    if (1'b1 == reset) 
    begin
        partition_selector = 3'b000;
        routed_address     = {TOTAL_ADDRESS_SIZE{1'b0}};
    end 
    
    else if (address >= 0 && address < PARTITION_1_SIZE) 
    begin
        partition_selector = 3'b001;
        routed_address     = address;
        read_data = read_outputs[0];
    end 
    
    else if ((address >= PARTITION_1_SIZE) && (address < (PARTITION_1_SIZE + PARTITION_2_SIZE))) 
    begin
        partition_selector = 3'b010;
        routed_address     = address - PARTITION_1_SIZE;
        read_data = read_outputs[1];
    end 
    
    else if (address >= (PARTITION_1_SIZE + PARTITION_2_SIZE) && (address < FULL_MEMORY_SIZE)) 
    begin
        partition_selector = 3'b100;
        routed_address     = address - (PARTITION_1_SIZE + PARTITION_2_SIZE);
        read_data = read_outputs[2];
    end
    
    //else if (address >= FULL_MEMORY_SIZE) 
    else
    begin
        partition_selector = 3'b000; // Invalid
        routed_address     = {TOTAL_ADDRESS_SIZE{1'bx}}; // Optional: flag
        read_data = 8'hFF;
    end
end

/*
always @ *
begin
    case(partition_selector)
        3'b001:     read_data <= read_outputs[0];
        3'b010:     read_data <= read_outputs[1];
        3'b100:     read_data <= read_outputs[2];
    endcase
    
end
*/



assign overflow_flag_out = address > (FULL_MEMORY_SIZE-1) ? 1'b1: 1'b0;
endmodule
