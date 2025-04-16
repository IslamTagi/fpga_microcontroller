
/*
 RandomAccessMemory Testbench
 ----------------------------
 By: Ryan Jamal
 Date: 16.04.2025
 
 Description
 ------------
 Testbench for RandomAccessMemory.
 Tests:
    - Loops through each address and writes the address value to the register (modulo word width)
    - resets all values and checks if output equals zero
    - checks overflow flag when given too large address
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

`timescale 1ns / 100ps

module RandomAccessMemory_tb;

//  Parameters for clock signal in simulation
localparam CLOCK_FREQ   = 50000000;
real CLOCK_PERIOD       =  1e9 / $itor(CLOCK_FREQ);
real HALF_CLOCK_PERIOD  = (1e9 / $itor(CLOCK_FREQ)) / 2.0;


//  Parameters, inputs and outputs for the dut
localparam   WORD_SIZE                     = 16;
localparam   INTERNAL_STATE_ADDRESS_SIZE   = 5;
localparam   GENERAL_MEMORY_ADDRESS_SIZE   = 4;
localparam   PERIPHERALS_ADDRESS_SIZE      = 3;
localparam   MAX_ADDRESS        =  2**INTERNAL_STATE_ADDRESS_SIZE +
                                   2**GENERAL_MEMORY_ADDRESS_SIZE +
                                   2**PERIPHERALS_ADDRESS_SIZE - 1;
localparam   TOTAL_ADDRESS_SIZE = `CLOG2(MAX_ADDRESS);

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
    .overflow_flag      (overflow_flag)
);


//  i: Loop variable
//  bool_test_failed: Boolean set to 1 if an error is detected within a test
integer i = 0;
integer bool_test_failed = 0;

//  Monitoring block
initial 
begin
    $monitor("Monitor: %d ns, clock: %b, reset: %b, address: %d, write_enable: %b, write_data: %d, read_data: %d, overflow_flag: %b",
              $time, clock, reset, address, write_enable, write_data, read_data, overflow_flag); 
end


//  Intialisation logic block
initial 
begin
    address = 0;
    write_enable = 0;
    write_data = 0;
    clock = 1'b1;
    reset = 1'b1;
    #CLOCK_PERIOD; 
    reset = 1'b0;
    #CLOCK_PERIOD; 
    write_enable = 1'b1; 
end


//  Test bench logic
initial
begin

    //  waiting 10 clock cycles before running test - giving time for initialisation logic block to finish running
    repeat(10) @ (posedge clock);
    
    $display("\n===============================   Test Started   ===============================\n");

    
    /*   ====================================================================================================
     *   Test 1 - Loops through each address and writes the address value to the register (modulo word width)
     *   ====================================================================================================
     */
    for (i = 0; i <= MAX_ADDRESS; i = i + 1)
    begin
    
        address = i;
        write_data = i % (2**WORD_SIZE);
        #CLOCK_PERIOD;
        
        //  Sets bool_test_failed to true if read_data is not equal to previous i value
        if (i != read_data || overflow_flag == 1)
        begin
            bool_test_failed = 1;
            $display("Error at %d ns, address = %d, i = %d, clock = %b, read_data = %d, overflow_flag = %b", 
                      $time, address, i, clock, read_data, overflow_flag); 
        end 
    end
    
    //  Check if test failed
    if (0 == bool_test_failed)
    begin
        $display("\nTEST 1: SUCCESS\n");
    end
    
    else
    begin
        $display("\nTEST 1: FAIL\n");
    end

    bool_test_failed = 0;
    
    
    /*   =======================================================================
     *       Test 2 - resets all values and checks if output equals zero
     *   =======================================================================
     */
     
    write_enable = 0;
    address = 0;
    write_data = 200; //  magic number to ensure nothing's being written while write_enable = 0
    
    reset = 1'b1;
    #CLOCK_PERIOD;
    reset = 1'b0;
    #CLOCK_PERIOD;
    
    //  Loops through each address and checks read_data
    for (i = 0; i <= MAX_ADDRESS; i = i + 1)
    begin
        address = i;
        #CLOCK_PERIOD;
        
        //  Sets bool_test_failed to true if read_data is not equal to zero
        if (read_data != 0  || overflow_flag == 1)
        begin
            bool_test_failed = 1;
            $display("Error at %d ns, address = %d, i = %d, clock = %b, read_data = %d, overflow_flag = %b", 
                      $time, address, i, clock, read_data, overflow_flag);  
        end 
    end
    
    //  Check if test failed
    if (0 == bool_test_failed)
    begin
        $display("\nTEST 2: SUCCESS\n");
    end
    
    else
    begin
        $display("\nTEST 2: FAIL\n");
    end

    bool_test_failed = 0;
    
    
    /*   =======================================================================
     *         Test 3 - checks overflow flag when given too large address
     *   =======================================================================
     */
    
    write_data = 200;  //  magic number
    write_enable = 1;
    #CLOCK_PERIOD;
    
    //  loops through all values between maximum valid address and total address ceiling
    for (i = MAX_ADDRESS + 1; i < 2**TOTAL_ADDRESS_SIZE; i = i + 1)
    begin
        address = i;
        #CLOCK_PERIOD;
        
        //  Sets bool_test_failed to true if outputs are unexpected
        if (overflow_flag != 1 || read_data != {WORD_SIZE{1'b1}})
        begin
            bool_test_failed = 1;
            $display("Error at %d ns, address = %d, i = %d, clock = %b, read_data = %d, overflow_flag = %b", 
                      $time, address, i, clock, read_data, overflow_flag); 
        end
    end
    
    //  Check if test failed
    if (0 == bool_test_failed)
    begin
        $display("\nTEST 3: SUCCESS\n");
    end
    
    else
    begin
        $display("\nTEST 3: FAIL\n");
    end

    $stop();
    
end

always 
begin
    #HALF_CLOCK_PERIOD;
    clock = ~clock;
end
//*/

endmodule