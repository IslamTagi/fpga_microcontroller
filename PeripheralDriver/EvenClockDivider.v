/*
 Even Clock Divider 
 ----------------------------
 By: Islam Mohamed
 Date: 18.04.2025
 
 Description
 ------------
 Block in charge of outputing function of input clock based on configured scaling value (must be even number)
 
 Chip Parameters 
 ------------
 WORD_SIZE: width of prescale value
 reset: resets state of clock_out to 1'b0
 clock_in: input clock source to be scaled
 clock_enable: starts scaling clock value
 prescale_value: how much to downscale clock_in by
 clock_out: output function of clock source f_clock_out = (f_clock_in/prescale_value) 
 prescale_error: set if prescale value is odd
*/

module EvenClockDivider
#(
    parameter WORD_SIZE = 8
)
(
    // inputs
    input                   reset,
    input                   clock_in,
    input                   clock_enable,
    input [WORD_SIZE-1:0]   prescale_value,
    
    // outputs
    output reg              clock_out,
    output                  prescale_error
);

reg [WORD_SIZE-1:0] counter = {WORD_SIZE{1'b0}};

always @ (posedge clock_in)
begin
    if(1'b1 == reset)
    begin
        counter <= {WORD_SIZE{1'b0}};
        clock_out <= 1'b0;
    end
    else if (1'b1 == clock_enable && prescale_value > 1)
    begin
        if(counter >= (prescale_value>>1)-1) // for prescale of n need to toggle every (n/2 - 1)
        begin
            clock_out <= ~clock_out;
            counter <= {WORD_SIZE{1'b0}}; // reset counter
        end
        else
        begin
            counter <= counter + 1;
        end
    end
    
end

assign prescale_error = prescale_value[0] | (prescale_value == 0);

endmodule