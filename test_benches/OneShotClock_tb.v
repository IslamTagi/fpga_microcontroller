/*
 OneShotClock Testbench
 ----------------------------
 By: Islam Mohamed
 Date: 18.04.2025
 
 Description
 ------------
 Testbench for OneShotClock.
 Tests:
    - clocking at 1/2 speed
    - clocking at 1/8 speed
    - clocking at 1/9 speed    
*/

`timescale 1 ns/100 ps

module OneShotClock_tb;

localparam CLOCK_FREQ   = 50000000;
real CLOCK_PERIOD       =  1e9 / $itor(CLOCK_FREQ);
real HALF_CLOCK_PERIOD  = (1e9 / $itor(CLOCK_FREQ)) / 2.0;


// parameters
localparam WORD_SIZE = 16;

//inputs
reg reset;
reg clock_in;
reg one_shot_enable;
reg [WORD_SIZE-1:0]  prescale_value;

// outputs
wire                impulse_out;

OneShotClock
#(
 .WORD_SIZE     (WORD_SIZE)
)
OneShotClock_dut
(
 .reset             (reset),
 .clock_in          (clock_in),
 .one_shot_enable   (one_shot_enable),
 .prescale_value    (prescale_value),
 .impulse_out       (impulse_out)
);

initial
begin
    $display("%d ns\tSimulation Started",$time);  
    $monitor("%d ns, reset: %b, clock_in: %b, one_shot_enable: %b, prescale_value: %d, impulse_out: %b",
              $time, reset, clock_in, one_shot_enable, prescale_value, impulse_out);
end

integer i =0;

initial
begin
   
    // reset clock driver block
    clock_in = 1'b0;
    #HALF_CLOCK_PERIOD;
    prescale_value = 8;
    one_shot_enable = 1'b0;
    reset = 1'b1;
    clock_in = 1'b1;
    #HALF_CLOCK_PERIOD;
    clock_in = 1'b0;
    reset = 1'b0;
      
    // TEST 1 - dividing by 2 
    prescale_value = 2;
    one_shot_enable = 1'b1;
    if(1'b0 == impulse_out)
    begin
        $display("TEST 1:1 ONE SHOT OFF SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:1 ONE SHOT OFF FAIL");
    end

    for(i=0; i<prescale_value+1; i = i+1)
    begin
        clock_in = 1'b1;
        #HALF_CLOCK_PERIOD;
        clock_in = 1'b0;
        #HALF_CLOCK_PERIOD;
    end

    if(1'b1 == impulse_out)
    begin
        $display("TEST 1:2 ONE SHOT ON SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:2 ONE SHOT ON FAIL"); 
    end

    clock_in = 1'b1;
    #HALF_CLOCK_PERIOD;
    clock_in = 1'b0;
    #HALF_CLOCK_PERIOD;

    if(1'b0 == impulse_out)
    begin
        $display("TEST 1:3 ONE SHOT OFF SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:3 ONE SHOT OFF FAIL");
    end
    
    $stop;

end

endmodule