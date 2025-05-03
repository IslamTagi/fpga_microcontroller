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
 timer_enable: enables the timer peripheral
 decrement_input: pulse that dictates when an the timer_value should be decremented
 auto_reload: input that resets timer_value to load_value when timer_value reaches 0
 load_value: value of which timer starts counting down from
 timer_value: current value of timer, useful for tracking how much time passed
 zero_flag: flag for when timer reaches end. stops if auto_reload is not set
*/

//TODO (IT): make test bench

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

reg loaded_once;
always @ (posedge clock_in)
begin
    if(1'b1 == reset)
    begin
        timer_value <= {WORD_SIZE{1'b0}};
        loaded_once <= 1'b0;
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
        loaded_once <= 1'b0; // reset so can be tuned to one shot later
    end
    else if (0 == timer_value && 1'b0 == loaded_once && 1'b1 == timer_enable)
    begin
        timer_value <= load_value;
        loaded_once <= 1'b1;
    end
end


endmodule