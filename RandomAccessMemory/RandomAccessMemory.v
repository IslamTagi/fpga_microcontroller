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
 WORD_SIZE: The width of the RAM in bits
 {SECTION}_ADDRESS_SIZE: Size of memory generated (2^ADDRESS_SIZE words will be generated)
 
 INPUT  clock: functions on positive clock edge
 INPUT  reset: clears all buffers
 INPUT  address: register to access for read/write
 INPUT  write_enable: set if write data should be written to address
 INPUT  write_data: data to write to register
 OUTPUT read_data: data being returned from register
 OUTPUT overflow_flag: flag set high if the address given is larger than the RAM size
 
*/

//Calculates ceil(log2(x))
//Source: ELEC5566 Module Material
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
 
`define TOTAL_ADDRESS_SIZE (`CLOG2(2**INTERNAL_STATE_ADDRESS_SIZE + 2**GENERAL_MEMORY_ADDRESS_SIZE + 2**PERIPHERALS_ADDRESS_SIZE))
    
module RandomAccessMemory
#(
    parameter   WORD_SIZE                     = 8,
    parameter   INTERNAL_STATE_ADDRESS_SIZE   = 3,
    parameter   GENERAL_MEMORY_ADDRESS_SIZE   = 3,
    
    // peripheral parameters
    parameter   PERIPHERALS_ADDRESS_SIZE      = 4,
    parameter   GPIO_SIZE                     = 4,
    parameter   SCREEN_DATA_SIZE              = 16
) 
(
    // sequential parameters
    input clock,
    input reset,

    // memory mappings
    input [(`TOTAL_ADDRESS_SIZE)-1:0]   address,
    input                               write_enable,
    input [WORD_SIZE-1:0]               write_data,
    output reg [WORD_SIZE-1:0]          read_data,
    output                              overflow_flag,

    // PIN ASSIGNMENTS
    input  [GPIO_SIZE-1:0]      gpio_write,
    output [WORD_SIZE-1:0]      dac_value,
    output                      timer_out,

    // PIN ASSIGNMENTS - SCREEN
    output                          lt24_wr_n,
    output                          lt24_rd_n,
    output                          lt24_cs_n,
    output                          lt24_rs,
    output                          lt24_reset_n,
    output [SCREEN_DATA_SIZE-1:0]   lt24_data,
    output                          lt24_lcd_on

);

//  local parameters: sizes of each memory partition
localparam PARTITION_1_SIZE         = 2**INTERNAL_STATE_ADDRESS_SIZE;
localparam PARTITION_2_SIZE         = 2**GENERAL_MEMORY_ADDRESS_SIZE;
localparam PARTITION_3_SIZE         = 2**PERIPHERALS_ADDRESS_SIZE;
localparam FULL_MEMORY_SIZE         = PARTITION_1_SIZE + PARTITION_2_SIZE + PARTITION_3_SIZE;                                             

//  registers and wires for internal routing
reg  [(`TOTAL_ADDRESS_SIZE)-1:0]   routed_address;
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
PeripheralInterface
#(
    .WORD_SIZE      (WORD_SIZE),
    .ADDRESS_SIZE   (PERIPHERALS_ADDRESS_SIZE),
    .GPIO_SIZE      (GPIO_SIZE),
    .SCREEN_DATA_SIZE(SCREEN_DATA_SIZE)
)
(
    // sequential parameters
    .clock  (clock),
    .reset  (reset),
    
    // memory mappings
    .address        (routed_address[PERIPHERALS_ADDRESS_SIZE-1:0]),
    .write_enable   (write_peripheral),
    .write_data     (write_data),
    .read_data      (read_outputs[2]),
    
    // PIN ASSIGNMENTS
    .gpio_write (gpio_write),
    .dac_value  (dac_value),
    .timer_out  (timer_out),

    // PIN ASSIGNMENTS - SCREEN
    .lt24_wr_n      (lt24_wr_n),
    .lt24_rd_n      (lt24_rd_n),
    .lt24_cs_n      (lt24_cs_n),
    .lt24_rs        (lt24_rs),
    .lt24_reset_n   (lt24_reset_n),
    .lt24_data      (lt24_data),
    .lt24_lcd_on    (lt24_lcd_on)

);

integer i;

//  adjusts address for each partition
//  e.g., if partition 2 starts at address = 8, routed_address gets set to (address - 8)
always @ *
begin

    if (1'b1 == reset) 
    begin
        routed_address     = {(`TOTAL_ADDRESS_SIZE){1'b0}};
        read_data = read_outputs[0];
    end 
    
    else if (address >= 0 && address < PARTITION_1_SIZE) 
    begin
        routed_address     = address;
        read_data = read_outputs[0];
    end 
    
    else if ((address >= PARTITION_1_SIZE) && (address < (PARTITION_1_SIZE + PARTITION_2_SIZE))) 
    begin
        routed_address     = address - PARTITION_1_SIZE;
        read_data = read_outputs[1];
    end 
    
    else if (address >= (PARTITION_1_SIZE + PARTITION_2_SIZE) && (address < FULL_MEMORY_SIZE)) 
    begin
        routed_address     = address - (PARTITION_1_SIZE + PARTITION_2_SIZE);
        read_data = read_outputs[2];
    end
    
    else
    begin
        routed_address = {(`TOTAL_ADDRESS_SIZE){1'bx}};
        read_data = {WORD_SIZE{1'b1}};
    end
end

//  overflow flag set high if address is larger than RAM
assign overflow_flag = address > (FULL_MEMORY_SIZE-1) ? 1'b1: 1'b0;

endmodule
