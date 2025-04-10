/*
 Counter N-bit 
 ----------------------------
 By: Thomas Carpenter
 Date: 13.02.2019
 
 Description
 ------------
 Up Counter for N bits
 
 Chip Parameters 
 ------------
 WIDTH: Size of value counted
 INCREMENT: How much to increment value by
 MAX_VALUE: Maximum value default is 2^WIDTH - 1
 
 clock: functions on positive clock edge
 reset: clears all buffers
 enable: increments when enable is high
 count_value: output is declared as "WIDTH" bits
 
*/

module CounterNBit 
#(
    parameter WIDTH = 10,
    parameter INCREMENT = 1,
    parameter MAX_VALUE = (2**WIDTH)-1
)
(   
    input                    clock,
    input                    reset,
    input                    enable,
    output reg [(WIDTH-1):0] count_value
);

always @ (posedge clock)
begin
    if (reset)
    begin
        //When reset is high, set back to 0
        count_value <= {(WIDTH){1'b0}};
    end 
    else if (enable) 
    begin
        //Otherwise counter is not in reset
        if (count_value >= MAX_VALUE[WIDTH-1:0])
        begin
            //If the counter value is equal or exceeds the maximum value
            count_value <= {(WIDTH){1'b0}};   //Reset back to 0
        end 
        else 
        begin
            //Otherwise increment
            count_value <= count_value + INCREMENT[WIDTH-1:0];
        end
    end
end

endmodule