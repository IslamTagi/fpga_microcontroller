/*
 ArithmeticLogicUnit Testbench
 ----------------------------
 By: Islam Mohamed
 Date: 05.04.2025
 
 Description
 ------------
 Testbench for ExampleModule.
 Tests:
    - adding values
    - subtracting values
    - anding values
    - setting values to 0
    - setting values to 1
    
*/

`timescale 1 ns/100 ps

module ArithmeticLogicUnit_tb;

// parameters
localparam WORD_SIZE = 16;
localparam X_INDEX = 0;
localparam Y_INDEX = 1;

//inputs
reg signed [WORD_SIZE-1:0]  x;
reg signed [WORD_SIZE-1:0]  y;
reg [1:0]                   zero_input;
reg [1:0]                   negate_input;
reg                         function_switch;
reg                         negate_output;

//outputs
wire                        zero_flag;
wire                        negative_flag;
wire signed [WORD_SIZE-1:0] computed_output;

ArithmeticLogicUnit
#(
 .WORD_SIZE     (WORD_SIZE)
)
ArithmeticLogicUnit_dut
(
 .x                 (x),
 .y                 (y),
 .zero_input        (zero_input),
 .negate_input      (negate_input),
 .function_switch   (function_switch),
 .negate_output     (negate_output),
 .zero_flag         (zero_flag),
 .negative_flag     (negative_flag),
 .computed_output   (computed_output)
);

initial
begin

    $display("%d ns\tSimulation Started",$time);  
    $monitor("%d ns, x: %d, y: %d, zero_i: %b, negate_i: %b, fn_switch: %b, negate_o: %b, z_flag: %b, ng_flag: %b, output: %d",
              $time, x, y, zero_input, negate_input, function_switch, negate_output, zero_flag, negative_flag, computed_output);
    
    // TEST 1 - setting output to 0
    x = {WORD_SIZE{1'b0}};
    y = {WORD_SIZE{1'b0}};
    zero_input      = 1'b0;
    negate_input    = 1'b0;
    function_switch = 1'b0;
    negate_output   = 1'b0;
    $display("Module Reset"); 
    #10;
    if(computed_output == 16'h0)
    begin
        $display("TEST 1:1 OUTPUT ZERO SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:1 OUTPUT ZERO FAIL"); 
    end
    if(zero_flag == 1'b1)
    begin
        $display("TEST 1:2 ZERO FLAG SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:2 ZERO FLAG FAIL"); 
    end
    
    // TEST 2 - outputting input value
    x = 16'hF00D;
    zero_input[X_INDEX] = 1'b0;
    zero_input[Y_INDEX] = 1'b1; // zero y
    negate_input[X_INDEX] = 1'b0;
    function_switch = 1'b1; // x + y
    negate_output = 1'b0;
    #10;
    if(computed_output == 16'hF00D) // x + 0 = x
    begin
        $display("TEST 2:1 OUTPUT INPUT SUCCESS"); 
    end
    else
    begin
        $display("TEST 2:1 OUTPUT INPUT FAIL"); 
    end
    
    // TEST 3 - flag checking
    x = 16'hF00;
    y = 16'hFFF;
    zero_input      = 2'b0;
    negate_input[X_INDEX] = 1'b0;
    negate_input[Y_INDEX] = 1'b1; // y = -y
    function_switch = 1'b1; // x + (-y)
    negate_output = 1'b0;
    #10;
    if(negative_flag == 1'b1)
    begin
        $display("TEST 3:1 NEGATIVE FLAG SUCCESS"); 
    end
    else
    begin
        $display("TEST 3:1 NEGATIVE FLAG FAIL"); 
    end
    
    // TEST 4 - checking arithmetic
    x = 9;
    y = 10;
    zero_input      = 2'b0;
    negate_input[X_INDEX] = 1'b0;
    negate_input[Y_INDEX] = 1'b1; // y = -y
    function_switch = 1'b1; // x + (-y)
    negate_output = 1'b0;
    #10;
    if(computed_output == -1)
    begin
        $display("TEST 4:1 SUBTRACTION SUCCESS"); 
    end
    else
    begin
        $display("TEST 4:1 SUBTRACTION FAIL"); 
    end
    
    x = 9;
    y = 10;
    zero_input      = 2'b0;
    negate_input      = 2'b0;
    function_switch = 1'b1; // x + y
    negate_output = 1'b0;
    #10;
    if(computed_output == 19)
    begin
        $display("TEST 4:2 ADDITION SUCCESS"); 
    end
    else
    begin
        $display("TEST 4:2 ADDITION FAIL"); 
    end
    
    x = 16'hF0F0;
    y = 16'h0F0F;
    zero_input      = 2'b0;
    negate_input      = 2'b0;
    function_switch = 1'b0; // x & y
    negate_output = 1'b0;
    #10;
    if(computed_output == 0)
    begin
        $display("TEST 4:3 AND SUCCESS"); 
    end
    else
    begin
        $display("TEST 4:3 AND FAIL"); 
    end
    
end

endmodule