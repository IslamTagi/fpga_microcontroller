/*
 Timer Clock
 ----------------------------
 By: Islam Mohamed
 Date: 18.04.2025
 
 Description
 ------------
 Block in charge of configuring the clock of a timer peripheral
 
 Chip Parameters 
 ------------
 WORD_SIZE: width of prescale value
 reset: resets state of impulse_out to 1'b0
 clock_in: input clock source to be scaled
 source_select: selects which clock source to use for impulse and clock_out
    - 1'b0 -> clock_in
    - 1'b1 -> divider_out
 mode_select: selects between a clock mode or impulse generator
    - 1'b0 -> impulse_out
    - 1'b1 -> divider_out
 divider_scalar: how much to downscale clock_in by
 impulse_scalar: count value for impulse output
 clock_out: output of timer clock
*/

module TimerClock
#(
    parameter WORD_SIZE = 8
)
(
    // inputs
    input                   reset,
    input                   clock_in,
    input                   timer_clock_enable,
    input                   source_select,
    input                   mode_select,
    input [WORD_SIZE-1:0]   divider_scalar,
    input [WORD_SIZE-1:0]   impulse_scalar,
    
    // outputs
    output                  divider_flag,
    output                  clock_out
);

wire impulse_out;
wire divider_out;
wire clock_source;

OneShotClock
#(
    .WORD_SIZE  (WORD_SIZE)
)
one_shot_clock
(
    .reset              (reset),
    .clock_in           (clock_source),
    .one_shot_enable    (timer_clock_enable),
    .prescale_value     (impulse_scalar),
    .impulse_out        (impulse_out)
);

EvenClockDivider
#(
    .WORD_SIZE  (WORD_SIZE)
)
clock_divider
(
    .reset              (reset),
    .clock_in           (clock_in),
    .clock_enable       (source_select),
    .prescale_value     (divider_scalar),
    .prescale_error     (divider_flag),
    .clock_out          (divider_out)
);
//TODO (IT): Make testbench

assign clock_source = source_select ? divider_out : clock_in;
assign clock_out = mode_select ? divider_out : impulse_out;

endmodule