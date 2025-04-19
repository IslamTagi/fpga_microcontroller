/*
 One Shot Clock
 ----------------------------
 By: Islam Mohamed
 Date: 18.04.2025
 
 Description
 ------------
 Block in charge of outputting impulse based on clock input
 
 Chip Parameters 
 ------------
 WORD_SIZE: width of prescale value
 reset: resets state of impulse_out to 1'b0
 clock_in: input clock source to be scaled
 one_shot_enable: starts enabling clock value
 prescale_value: how much to downscale clock_in by
 impulse_out: impulse on clock frequency
*/

module OneShotClock
#(
    parameter WORD_SIZE = 8
)
(
    // inputs
    input                   reset,
    input                   clock_in,
    input                   one_shot_enable,
    input [WORD_SIZE-1:0]   prescale_value,
    
    // output
    output reg              impulse_out
);

reg [WORD_SIZE-1:0] counter = {WORD_SIZE{1'b0}};

//TODO (IT): Make testbench

always @ (posedge clock_in)
begin
    impulse_out <= 1'b0;
    if(1'b1 == reset)
    begin
        counter <= {WORD_SIZE{1'b0}};
    end
    else if (1'b1 == one_shot_enable && prescale_value > 0)
    begin
        if(counter == prescale_value - 1) // toggle when counter meets scalar
        begin
            impulse_out <= 1'b1;
            counter <= {WORD_SIZE{1'b0}}; // reset counter
        end
        else
        begin
            counter <= counter + 1;
        end
    end
    
end

endmodule