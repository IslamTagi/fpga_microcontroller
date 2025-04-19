/*
 Timer Peripheral
 ----------------------------
 By: Islam Mohamed
 Date: 18.04.2025
 
 Description
 ------------
 Timer Peripheral Block, including associated registers and control over timer
 
 Chip Parameters 
 ------------
 WORD_SIZE: width of prescale value
 //TODO (IT): fill params
*/

module TimerPeripheral
#(
    parameter WORD_SIZE = 8
)
(
    // sync logic
    input                       clock,
    input                       reset,

    // register mapping
    input                      timer_enable,
    input                      auto_reload,
    input                      mode_select,
    input                      source_select,
    input      [WORD_SIZE-1:0] divider_scalar,
    input      [WORD_SIZE-1:0] impulse_scalar,
    input      [WORD_SIZE-1:0] load_value,
    output     [WORD_SIZE-1:0] timer_value,

        // Output signals
    output                     zero_flag,
    output                     clock_out,
    output                     prescale_error
);

wire clock_wire;

// One-shot or 50% duty clock generator (with clock divider)
TimerClock 
#(
    .WORD_SIZE(WORD_SIZE)
)
timer_clock
(
    .reset              (reset),
    .clock_in           (clock),
    .timer_clock_enable (timer_enable),
    .source_select      (source_select),
    .mode_select        (mode_select),
    .divider_scalar     (divider_scalar),
    .impulse_scalar     (impulse_scalar),
    .divider_flag       (prescale_error),
    .clock_out          (clock_wire)
);

// Countdown timer logic
TimerController 
#(
    .WORD_SIZE(WORD_SIZE)
)
timer_controller
(
    .reset              (reset),
    .clock_in           (clock),
    .timer_enable       (timer_enable),
    .decrement_input    (clock_wire),
    .auto_reload        (auto_reload),
    .load_value         (load_value),
    .timer_value        (timer_value),
    .zero_flag          (zero_flag)
);

assign clock_out = clock_wire;

endmodule