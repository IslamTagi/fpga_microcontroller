/*
 Pulse-Width Modulation Generator
 ----------------------------
 By: Islam Mohamed
 Date: 12.05.2025
 
 Description
 ------------
 Block in charge of modifying duty cycle based on impulse input
 
 Chip Parameters 
 ------------
 WORD_SIZE: width of prescale value
 clock: frequency of read of impulse and reset
 reset: resets state of impulse_out to 1'b0
 impulse_in: input impulse for pwm frequency
 duty_cycle: value of HIGH for duty cycle (word size*1 is always high)
 pwm_out: modulated output wave
 
*/

module PulseWidthModulationGenerator
#(
    parameter WORD_SIZE = 8
)
(
    // inputs
    input                   clock,
    input                   reset,
    input                   impulse_in,
    input [WORD_SIZE-1:0]   duty_cycle,
    
    // output
    output reg              pwm_out
);

reg [WORD_SIZE-1:0] counter = {WORD_SIZE{1'b0}};

always @(posedge clock) 
begin
    if (1'b1 == reset) 
    begin
        counter <= 0;
        pwm_out <= 0;
    end
    else if (1'b1 == impulse_in) 
    begin
        // Update counter
        counter <= (counter == {WORD_SIZE{1'b1}}) ? 0 : counter + 1;

        // Determine PWM output
        pwm_out <= (counter < duty_cycle);
    end
end


endmodule