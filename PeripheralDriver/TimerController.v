/*
 Timer Controller
 ----------------------------
 By: Islam Mohamed
 Date: 18.04.2025
 
 Description
 ------------
 Block in charge of timer peripheral logic
 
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

module TimerController
#(
    parameter WORD_SIZE = 8
)
(
    // inputs
    input                       reset,
    input                       clock_in,
    input                       timer_enable,
    input                       decrement_input,
    input                       auto_reload,
    input [WORD_SIZE-1:0]       load_value,
    
    // outputs
    output reg [WORD_SIZE-1:0]  timer_value,
    output reg                  zero_flag
);

always @ (posedge clock_in)
begin
    if(1'b1 == reset)
    begin
        timer_value <= {WORD_SIZE{1'b0}};
    end
    else if(1'b1 == timer_enable)
    begin
        if(1'b1 == decrement_input && timer_value > 0)
        begin
            timer_value <= timer_value - 1;
        end
    end

    zero_flag <= (timer_value == 0); // set flag if counter was 0 before reloading

    if(0 == timer_value && 1'b1 == auto_reload && 1'b1 == timer_enable)
    begin
        timer_value <= load_value;
    end
end


endmodule