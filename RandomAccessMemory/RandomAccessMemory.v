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
    parameter   WORD_SIZE                     = 8,
    parameter   INTERNAL_STATE_ADDRESS_SIZE   = 3,
    parameter   GENERAL_MEMORY_ADDRESS_SIZE   = 3,
    parameter   PERIPHERALS_ADDRESS_SIZE      = 3,
    parameter   TOTAL_ADDRESS_SIZE =    INTERNAL_STATE_ADDRESS_SIZE + 
                                        GENERAL_MEMORY_ADDRESS_SIZE + 
                                        PERIPHERALS_ADDRESS_SIZE

) 
(
    //  sequential parameters
    input clock,
    input reset,

    // memory mappings
    input [TOTAL_ADDRESS_SIZE-1:0]    address,
    input                             write_enable,
    input [WORD_SIZE-1:0]             write_data,
    output reg [WORD_SIZE-1:0]        read_data
);


//  a register to route the read/write to the correct partition
reg  [2:0]                      partition_selector;
reg  [TOTAL_ADDRESS_SIZE-1:0]   routed_address;
wire [WORD_SIZE-1:0]            read_outputs [0:2];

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
    .address        (routed_address),
    .write_enable   (partition_selector[0] & write_enable),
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
    .address        (routed_address),
    .write_enable   (partition_selector[1] & write_enable),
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
    .address        (routed_address),
    .write_enable   (partition_selector[2] & write_enable),
    .write_data     (write_data),
    .read_data      (read_outputs[2])
);

integer i;

always @ (posedge clock)
begin
    if (1'b1 == reset)
    begin
        partition_selector = 3'b0;
        routed_address = 3'b0;
    end
    else
        begin
        if (address >= 2**INTERNAL_STATE_ADDRESS_SIZE)
        begin
            if (address < 2**INTERNAL_STATE_ADDRESS_SIZE + 2**GENERAL_MEMORY_ADDRESS_SIZE)
            begin
                partition_selector = 3'b010;
                routed_address = address - 2**INTERNAL_STATE_ADDRESS_SIZE;
            end
            else
            begin
                partition_selector = 3'b100;
                routed_address = address - (2**INTERNAL_STATE_ADDRESS_SIZE + 2**GENERAL_MEMORY_ADDRESS_SIZE);
            end
        end
        else
        begin
            partition_selector = 3'b001;
            routed_address = address;
        end
    end
end

always @ (partition_selector)
begin
    case(partition_selector)
        3'b001:     read_data <= read_outputs[0];
        3'b010:     read_data <= read_outputs[1];
        3'b100:     read_data <= read_outputs[2];
        default:    read_data <= {WORD_SIZE{1'b0}};
    endcase
    
end

endmodule
