/*
 TimerClock Testbench
 ----------------------------
 By: Islam Mohamed
 Date: 19.04.2025

 Description
 ------------
 Testbench for TimerClock.
 Tests:
    - Impulse from direct clock input
    - Impulse using divider as input
*/

`timescale 1 ns / 100 ps

module TimerClock_tb;

localparam CLOCK_FREQ       = 50000000;
real CLOCK_PERIOD       =  1e9 / $itor(CLOCK_FREQ);
real HALF_CLOCK_PERIOD  = (1e9 / $itor(CLOCK_FREQ)) / 2.0;
localparam WORD_SIZE        = 16;

// DUT inputs
reg reset;
reg clock_in;
reg timer_clock_enable;
reg source_select;
reg mode_select;
reg [WORD_SIZE-1:0] divider_scalar;
reg [WORD_SIZE-1:0] impulse_scalar;

reg pulse_detected;

// DUT outputs
wire divider_flag;
wire clock_out;

// Device Under Test
TimerClock #(
    .WORD_SIZE(WORD_SIZE)
) TimerClock_dut (
    .reset(reset),
    .clock_in(clock_in),
    .timer_clock_enable(timer_clock_enable),
    .source_select(source_select),
    .mode_select(mode_select),
    .divider_scalar(divider_scalar),
    .impulse_scalar(impulse_scalar),
    .divider_flag(divider_flag),
    .clock_out(clock_out)
);

initial begin
    $display("%d ns\tSimulation Started", $time);
    $monitor("%d ns, reset: %b, clk: %b, enable: %b, src: %b, mode: %b, imp: %d, div: %d, out: %b, flag: %b",
        $time, reset, clock_in, timer_clock_enable, source_select, mode_select, impulse_scalar, divider_scalar, clock_out, divider_flag);
end

integer i = 0;

initial begin
    // Initialise
    clock_in            = 0;
    timer_clock_enable  = 0;
    reset               = 1;
    source_select       = 0;
    mode_select         = 0;
    impulse_scalar      = 3;
    divider_scalar      = 4;

    #HALF_CLOCK_PERIOD;
    clock_in = 1'b1; #HALF_CLOCK_PERIOD;
    clock_in = 1'b0;
    reset = 0;

    // === TEST 1: Impulse from clock_in ===
    $display("TEST 1: Impulse from clock_in");
    mode_select         = 0;
    source_select       = 0;
    timer_clock_enable  = 1'b1;
    impulse_scalar      = 3;

    for(i = 0; i < 4; i = i + 1) 
    begin
        clock_in = 1'b1; #HALF_CLOCK_PERIOD;
        clock_in = 1'b0; #HALF_CLOCK_PERIOD;
    end

    if (clock_out == 1'b1)
    begin
        $display("TEST 1:1 IMPULSE ON SUCCESS");
    end
    else
    begin
        $display("TEST 1:1 IMPULSE ON FAIL");
    end

    clock_in = 1'b1;
    #HALF_CLOCK_PERIOD;
    clock_in = 1'b0;
    #HALF_CLOCK_PERIOD;

    if (clock_out == 1'b0)
    begin
        $display("TEST 1:2 IMPULSE CLEARED SUCCESS");
    end
    else
    begin
        $display("TEST 1:2 IMPULSE CLEARED FAIL");
    end

    // === TEST 2: Impulse from divider ===
    $display("TEST 2: Impulse from divider");
    mode_select         = 0;
    source_select       = 1;
    timer_clock_enable  = 1;
    impulse_scalar      = 2;
    divider_scalar      = 4;

    pulse_detected = 0;


    for(i = 0; i < 32; i = i + 1)
    begin
        clock_in = 1'b1; 
        #HALF_CLOCK_PERIOD;
        clock_in = 1'b0; 
        #HALF_CLOCK_PERIOD;

        if (clock_out == 1'b1)
        begin
            pulse_detected = 1;
        end
    end

    if (1'b1 == pulse_detected)
    begin
        $display("TEST 2:1 IMPULSE FROM DIVIDER SUCCESS");
    end
    else
    begin
        $display("TEST 2:1 IMPULSE FROM DIVIDER FAIL");
    end

    $stop;
end

endmodule
