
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

//  parameters for clock signal in simulation
localparam CLOCK_FREQ = 50000000;
localparam RESET_CYCLES = 1;


//  parameters, inputs and outputs for the dut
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
    .overflow_flag_out  (overflow_flag)
);

/*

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
    #10;
    
    write_enable = 1'b1;
     
    for (i = 0; i <= 2**TOTAL_ADDRESS_SIZE; i = i + 1)
    begin
    
        
        address = i;
        write_data = i;
        $display("Display: %d ns, clock: %b, reset: %b, address: %d, write_enable: %b, write_data: %d, read_data: %d, overflow_flag: %b",
              $time, clock, reset, address, write_enable, write_data, read_data, overflow_flag); 
        clock = 1'b1;
        #10;
        clock = 1'b0;
        #10;
        
        
        if(read_data != i) 
        begin
            $display("Error: read_data = %d when i = %d", read_data, i);
        end 
        
        
    end
    
end
*/

///*

//  test init


integer loopVal = 0;

initial
begin
    $monitor("Monitor: %d ns, clock: %b, reset: %b, address: %d, write_enable: %b, write_data: %d, read_data: %d, overflow_flag: %b",
            $time, clock, reset, address, write_enable, write_data, read_data, overflow_flag); 

    address = 0;
    write_enable = 0;
    write_data = 0;
    
    clock = 1'b0;
    reset = 1'b1;
    #20; //clock = 1->0
    reset = 1'b0;
    #20; // clock -> 0
    write_enable = 1'b1; 

    /*
    for (loopVal = 0; loopVal <= MAX_ADDRESS; loopVal = loopVal + 1)
    begin
        address = loopVal;
        write_data = loopVal % (2**WORD_SIZE);
        $display("Display: %d ns, clock: %b, reset: %b, address: %d, write_enable: %b, write_data: %d, read_data: %d, overflow_flag: %b",
                $time, clock, reset, address, write_enable, write_data, read_data, overflow_flag);

        #20;
    end
    
    $stop();
    */
    
end


//  i: loop variable for each test state
//  test_index: loops through each test state
//  fail_counter: increments for each failed iteration within a test
integer i = 0;
integer test_index = 1;
integer bool_test_failed = 0;


always @ (posedge clock)
begin
    
    //  Test 1 - Loops through each address and writes the address value to the register (modulo word width)
    if(1 == test_index)
    begin
        
        //  if i has looped through each address, resets values and moves onto next test
        if(i == MAX_ADDRESS)
        begin
        
            if (1 == bool_test_failed)
            begin
                $display("TEST 1: SUCCESS");
            end
            
            else
            begin
                $display("TEST 1: FAIL");
            end
        
            test_index = test_index + 1;
            i = 0;
            bool_test_failed = 0;
            write_enable = 0;
            address=0;
        end
        
        //  else, checks for errors and increments relevant variables
        else 
        begin
            
            
            //  error-handling: sets bool_test_failed to true if read_data is not equal to previous i value
            if (i != read_data + 1)
            begin
                bool_test_failed = 1;
                $display("Error!: At %d ns, when address = %d and i = %d and clock = %b, read_data = %d", 
                $time, address, i, clock, read_data); 
            end 
            
            i = i + 1;
            address = i;
            write_data = i % (2**WORD_SIZE);
            $display("Display: %d ns, clock: %b, reset: %b, address: %d, write_enable: %b, write_data: %d, read_data: %d, overflow_flag: %b",
              $time, clock, reset, address, write_enable, write_data, read_data, overflow_flag); 
        end
    end
    
    
    //  Test 2 - resets all values and checks if output equals zero
    else if(2 == test_index)
    begin
        
        //  if statements ensure the resetting occurs across multiple clock cycles
        
        //  iteration 1: set reset high
        if (0 == i) 
        begin
        reset = 1'b1;
        i = i + 1;
        end 
    
        //  iteration 2: set reset low
        else if (1 == i) 
        begin
            reset = 1'b0;
            i = 2;
        end
        
        //  iteration 3: check if output is zero and display results accordingly
        else if (2 == i)
        begin
        
            if (read_data == 0)
            begin
                $display("TEST 2: SUCCESS");
            end
            
            else
            begin
                $display("TEST 2: FAIL");
            end
        
            test_index = test_index + 1;
            i = 0;
        end
    end
    
    //  Test 3 - checks if all rows in RAM equals zero after resetting in test 2
    else if (3 == test_index)
    begin
    
        //  if i has looped through each address, resets values and moves onto next test
        if(i > MAX_ADDRESS)
        begin
        
            if (1 == bool_test_failed)
            begin
                $display("TEST 3: SUCCESS");
            end
            
            else
            begin
                $display("TEST 3: FAIL");
            end
        
            test_index = test_index + 1;
            i = 0;
            bool_test_failed = 0;
        end
    
        //  else, checks for errors and increments relevant variables
        else 
        begin
            
            //  error-handling: sets bool_test_failed to true if read_data != 0
            if (0 != read_data)
            begin
                bool_test_failed = 1;
                $display("Error!: After resetting, read_data = %d at address = %d", read_data, address);
            end
            
            i = i + 1;
            address = i;
            write_data = i % (2**WORD_SIZE);
        end
        
    end
    
    
    //  Test 4 - checks output during address overflow 
    else if (4 == test_index)
    begin
    
        //  iteration 1: setting address to above RAM size
        if (0 == i)
        begin
            address =   2**(TOTAL_ADDRESS_SIZE - 1);
            write_enable = 1;
            write_data = 200;
            i = i + 1;
        end
        
        else if (1 == i)
        begin
            if(overflow_flag == 0 && read_data == {WORD_SIZE{1'b1}})
            begin
                $display("TEST 4: SUCCESS");
            end
            
            else
            begin
                $display("TEST 4: FAIL");
            end
            
            test_index = test_index + 1;
            
        end
    end
    
    else
    begin
        $stop();
    end
end


//  generating synchronous clock cycles for simulation
real HALF_CLOCK_PERIOD = (1e9 / $itor(CLOCK_FREQ)) / 2.0;
integer half_cycles = 0;

always 
begin
    #HALF_CLOCK_PERIOD;
    clock = ~clock;
end
//*/

endmodule