/*
 EvenClockDivider Testbench
 ----------------------------
 By: Islam Mohamed
 Date: 18.04.2025
 
 Description
 ------------
 Testbench for EvenClockDivider.
 Tests:
    - clocking at 1/2 speed
    - clocking at 1/8 speed
    - clocking at 1/9 speed    
*/

`timescale 1 ns/100 ps

module EvenClockDivider_tb;

localparam CLOCK_FREQ   = 50000000;
real CLOCK_PERIOD       =  1e9 / $itor(CLOCK_FREQ);
real HALF_CLOCK_PERIOD  = (1e9 / $itor(CLOCK_FREQ)) / 2.0;


// parameters
localparam WORD_SIZE = 16;

//inputs
reg reset;
reg clock_in;
reg clock_enable;
reg [WORD_SIZE-1:0]  prescale_value;

// outputs
wire                clock_out;
wire                prescale_error;

EvenClockDivider
#(
 .WORD_SIZE     (WORD_SIZE)
)
EvenClockDivider_dut
(
 .reset             (reset),
 .clock_in          (clock_in),
 .clock_enable      (clock_enable),
 .prescale_value    (prescale_value),
 .clock_out         (clock_out),
 .prescale_error    (prescale_error)
);

initial
begin
    $display("%d ns\tSimulation Started",$time);  
    $monitor("%d ns, reset: %b, clock_in: %b, clock_enable: %b, prescale_value: %d, clock_out: %b, prescale_error: %b",
              $time, reset, clock_in, clock_enable, prescale_value, clock_out, prescale_error);
end

integer i =0;

initial
begin
   
    // reset clock driver block
    clock_in = 1'b0;
    #HALF_CLOCK_PERIOD;
    prescale_value = 8;
    clock_enable = 1'b0;
    reset = 1'b1;
    clock_in = 1'b1;
    #HALF_CLOCK_PERIOD;
    clock_in = 1'b0;
    reset = 1'b0;
    
    // TEST 1 - dividing by 2 
    prescale_value = 2;
    clock_enable = 1'b1;
    if(1'b0 == clock_out)
    begin
        $display("TEST 1:1 CLOCK OFF SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:1 CLOCK OFF FAIL");
    end

    for(i=0; i<prescale_value; i = i+1)
    begin
        clock_in = 1'b1;
        #HALF_CLOCK_PERIOD;
        clock_in = 1'b0;
        #HALF_CLOCK_PERIOD;
    end

    if(1'b1 == clock_out)
    begin
        $display("TEST 1:2 CLOCK ON SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:2 CLOCK ON FAIL"); 
    end
    
    // reset clock driver block
    clock_in = 1'b0;
    #HALF_CLOCK_PERIOD;
    prescale_value = 8;
    clock_enable = 1'b0;
    reset = 1'b1;
    clock_in = 1'b1;
    #HALF_CLOCK_PERIOD;
    clock_in = 1'b0;
    reset = 1'b0;
    
    // TEST 2 - dividing by 8 
    prescale_value = 8;
    clock_enable = 1'b1;
    if(1'b0 == clock_out)
    begin
        $display("TEST 2:1 CLOCK OFF SUCCESS"); 
    end
    else
    begin
        $display("TEST 2:1 CLOCK OFF FAIL");
    end

    for(i=0; i<prescale_value; i = i+1)
    begin
        clock_in = 1'b1;
        #HALF_CLOCK_PERIOD;
        clock_in = 1'b0;
        #HALF_CLOCK_PERIOD;
    end

    if(1'b1 == clock_out)
    begin
        $display("TEST 2:2 CLOCK ON SUCCESS"); 
    end
    else
    begin
        $display("TEST 2:2 CLOCK ON FAIL"); 
    end
    
    
    // reset clock driver block
    clock_in = 1'b0;
    #HALF_CLOCK_PERIOD;
    prescale_value = 8;
    clock_enable = 1'b0;
    reset = 1'b1;
    clock_in = 1'b1;
    #HALF_CLOCK_PERIOD;
    clock_in = 1'b0;
    reset = 1'b0;
    
    // TEST 3 - dividing by 8 
    prescale_value = 9;
    clock_enable = 1'b1;
    #HALF_CLOCK_PERIOD;
    clock_in = 1'b1;
    #HALF_CLOCK_PERIOD;
    if(1'b1 == prescale_error)
    begin
        $display("TEST 3:1 PRESCALE ERROR SUCCESS"); 
    end
    else
    begin
        $display("TEST 3:1 PRESCALE ERROR FAIL");
    end

    $stop;

end

endmodule