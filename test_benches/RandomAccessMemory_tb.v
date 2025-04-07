`timescale 1ns / 100ps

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

module RandomAccessMemory_tb;

//  parameters for clock signal in simulation
localparam CLOCK_FREQ = 50000000;
localparam RESET_CYCLES = 1;


//  parameters, inputs (reg) and outputs (wire) for the dut
localparam   WORD_SIZE                     = 8;
localparam   INTERNAL_STATE_ADDRESS_SIZE   = 5;
localparam   GENERAL_MEMORY_ADDRESS_SIZE   = 4;
localparam   PERIPHERALS_ADDRESS_SIZE      = 3;
localparam TOTAL_ADDRESS_SIZE = `CLOG2(2**INTERNAL_STATE_ADDRESS_SIZE + 2**GENERAL_MEMORY_ADDRESS_SIZE + 2**PERIPHERALS_ADDRESS_SIZE);
localparam  MAX_ADDRESS = (2**TOTAL_ADDRESS_SIZE)-1;


reg                             clock;
reg                             reset;
reg [TOTAL_ADDRESS_SIZE-1:0]    address;
reg                             write_enable;
reg [WORD_SIZE-1:0]             write_data;
wire[WORD_SIZE-1:0]             read_data;
wire                            overflow_flag;

//  instantiating the dut
RandomAccessMemory
#(
    .WORD_SIZE                      (WORD_SIZE),
    .INTERNAL_STATE_ADDRESS_SIZE    (INTERNAL_STATE_ADDRESS_SIZE),
    .GENERAL_MEMORY_ADDRESS_SIZE    (GENERAL_MEMORY_ADDRESS_SIZE),
    .PERIPHERALS_ADDRESS_SIZE       (PERIPHERALS_ADDRESS_SIZE)
) 
RandomAccessMemory_dut
(
    .clock              (clock),
    .reset              (reset),
    .address            (address),
    .write_enable       (write_enable),
    .write_data         (write_data),
    .read_data          (read_data),
    .overflow_flag_out  (overflow_flag)
);

initial
begin
    $display("%d ns\tSimulation Started",$time);  
    $monitor("%d ns, clock: %b, reset: %b, address: %d, write_enable: %b, write_data: %d, read_data: %d, overflow_flag: %b",
              $time, clock, reset, address, write_enable, write_data, read_data, overflow_flag);
end

integer i = 0;

initial
begin

    address = 0;
    write_enable = 0;
    write_data = 0;
    
    clock = 1'b0;
    reset = 1'b1;
    #10;
    clock = 1'b1;
    #10;
    reset = 1'b0;
    #10;
    clock = 1'b0;
    
    write_enable = 1'b1;
    
    address = 10;
        write_data = 10;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        
        
        address = 40;
        write_data = 40;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        
        
        address = 53;
        write_data = 53;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        
        address = 9;
        write_data = 9;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        
        
        address = 41;
        write_data = 41;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        
        
        address = 52;
        write_data = 52;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        
        address = 32;
        write_data = 32;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        
        address = 33;
        write_data = 33;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        
        
        address = 48;
        write_data = 48;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
     
    /*
    for (i = 0; i <= 2**TOTAL_ADDRESS_SIZE; i = i + 1)
    begin
        
        
        
        if(read_data != i) 
        begin
            $display("Error: read_data = %d when i = %d", read_data, i);
        end
        
    
    end
    */
    
    
end

/*
initial
begin
    reset = 1'b1;
    #10;
    reset = 1'b0;
end

initial
begin
    clock = 0;
    address = 0;
    write_enable = 1;
    write_data = 0;
    #20;
end

integer i = 0;
integer test_index = 0;

always @ (posedge clock)
begin
    
    if(0 == test_index)
    begin
    
        i = i + 1;
        address = i;
        write_data = i;
        
        if(i == MAX_ADDRESS)
        begin
            test_index = 1;
            i = 0;
            write_enable = 0;
            address=0;
        end
    end
    
    
    else if(1 == test_index)
    begin
    
        
        
        i = i+1;
        address = i;
        
        if(i == MAX_ADDRESS)
        begin
            i = 0;
            reset = 1'b1;
            test_index = 2;
        end
    end
    
    
    else if (2 == test_index)
    begin
        reset = 1'b0;
        address = 0;
        test_index = 3;
    end
    
    else if (3 == test_index)
    begin
    
        
        
        i = i+1;
        address = i;
        
        if(MAX_ADDRESS == i)
        begin
            i = 0;
            test_index = 4;
            $stop;
        end
    end
end


real HALF_CLOCK_PERIOD = (1e9 / $itor(CLOCK_FREQ)) / 2.0;
integer half_cycles = 0;


always 
begin
    #HALF_CLOCK_PERIOD;
    clock = ~clock;
end
*/
endmodule