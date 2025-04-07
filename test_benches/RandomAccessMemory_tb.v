`timescale 1ns / 100ps

module RandomAccessMemory_tb;

localparam   WORD_SIZE                     = 8;
localparam   INTERNAL_STATE_ADDRESS_SIZE   = 3;
localparam   GENERAL_MEMORY_ADDRESS_SIZE   = 3;
localparam   PERIPHERALS_ADDRESS_SIZE      = 3;
localparam TOTAL_ADDRESS_SIZE = INTERNAL_STATE_ADDRESS_SIZE + GENERAL_MEMORY_ADDRESS_SIZE + PERIPHERALS_ADDRESS_SIZE;


reg                             clock;
reg                             reset;
reg [TOTAL_ADDRESS_SIZE-1:0]    address;
reg                             write_enable;
reg [WORD_SIZE-1:0]             write_data;
wire[WORD_SIZE-1:0]             read_data;

RandomAccessMemory
#(
    .WORD_SIZE                      (WORD_SIZE),
    .INTERNAL_STATE_ADDRESS_SIZE    (INTERNAL_STATE_ADDRESS_SIZE),
    .GENERAL_MEMORY_ADDRESS_SIZE    (GENERAL_MEMORY_ADDRESS_SIZE),
    .PERIPHERALS_ADDRESS_SIZE       (PERIPHERALS_ADDRESS_SIZE)
) 
RandomAccessMemory_dut
(
    .clock          (clock),
    .reset          (reset),
    .address        (address),
    .write_enable   (write_enable),
    .write_data     (write_data),
    .read_data      (read_data)
);

initial
begin
    clock = 1'b0;
    reset = 1'b1;
    
    address = 9;
    write_enable = 1'b0;
    write_data = 25;
    
    #1;
    
    clock = ~clock;
    
    #1;
    
    clock = ~clock;
    reset = ~reset;
    
    #1;
    clock = ~clock;
    #1;
    clock = ~clock;
    #1;
    clock = ~clock;
    #1;
    clock = ~clock;
    
    write_enable = 1'b1;
    #1;
    clock = ~clock;
    #1;
    clock = ~clock;
    write_enable = 1'b0;
    write_data = 50;
    #1;
    clock = ~clock;
    #1;
    clock = ~clock;
    #1;
    clock = ~clock;
    #1;
    clock = ~clock;
    address = 20;
    #1;
    clock = ~clock;
    #1;
    clock = ~clock;
    write_enable = 1'b1;
    #1;
    clock = ~clock;
    #1;
    clock = ~clock;
    
    
end

endmodule