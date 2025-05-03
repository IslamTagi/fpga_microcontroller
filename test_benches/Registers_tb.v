/*
Registers Testbench
----------------------------
By: Sergio Lopez Rubio
Date: 23.04.2025

Description:
------------
Testbench for Registers module.
Tests:
- Resetting A and D
- Loading A with inA
- Loading D with ALUout
- Ensuring hold when loadA/loadD are 0
*/

`timescale 1 ns / 100 ps

module Registers_tb;

// Parameters
localparam WORD_SIZE = 16;

// Inputs
reg                         clock;
reg                         reset;
reg [WORD_SIZE-1:0]         inA;
reg                         loadA;
reg [WORD_SIZE-1:0]         computed_output_ALU;
reg                         loadD;

// Outputs
wire [WORD_SIZE-1:0] A_register;
wire [WORD_SIZE-1:0] D_register;

// Instantiate DUT
Registers #(
    .WORD_SIZE(WORD_SIZE)
) Registers_dut (
    .clock(clock),
    .reset(reset),
    .inA(inA),
    .loadA(loadA),
    .A_register(A_register),
    .computed_output_ALU(computed_output_ALU),
    .loadD(loadD),
    .D_register(D_register)
);

// Clock generation
always #5 clock = ~clock;

initial begin
    $display("%t ns\tRegisters Testbench Started", $time);
    $monitor("%t ns | clock=%b | reset=%b | loadA=%b | loadD=%b | inA=%d | computed_output_ALU=%d | A=%d | D=%d",
        $time, clock, reset, loadA, loadD, inA, computed_output_ALU, A_register, D_register);

    // Init
    clock = 1'b0;
    reset = 1'b1;
    loadA = 1'b0;
    loadD = 1'b0;
    inA =   1'b0;
    computed_output_ALU = 1'b0;
    #10;

    // TEST 1 - Reset
    #10;
    if (A_register == 1'b0 && D_register == 1'b0)
    begin
        $display("TEST 1: RESET SUCCESS");
    end
    else
    begin
        $display("TEST 1: RESET FAIL");
    end
    reset = 1'b0;
    
    // TEST 2 - Load A
    inA = 16'hF00D;
    loadA = 1'b1;
    #10;
    if (A_register == 16'hF00D)
    begin
        $display("TEST 2: LOAD A SUCCESS");
    end
    else
    begin
        $display("TEST 2: LOAD A FAIL");
    end
    loadA = 1'b0;
    
    // TEST 3 - Load D
    computed_output_ALU = 16'hFE05;
    loadD = 1'b1;
    #10;
    loadD = 1'b0;
    if (D_register == 16'hFE05) 
    begin
        $display("TEST 3: LOAD D SUCCESS");
    end
    else
    begin
        $display("TEST 3: LOAD D FAIL");
    end
        
    // TEST 4 - Hold A and D
    inA = 16'hAAAA;
    computed_output_ALU = 16'hBBBB;
    #10;
    if (A_register == 16'h1234 && D_register == 16'h00FF) 
    begin
        $display("TEST 4: HOLD VALUES SUCCESS");
    end
    else
    begin
        $display("TEST 4: HOLD VALUES FAIL");
    end 
    
    // TEST 5 - Reset AGAIN
    reset = 1'b1;
    #10;
    if (A_register == 1'b0 && D_register == 1'b0)
    begin
        $display("TEST 5: RESET SUCCESS");
    end
    else
    begin
        $display("TEST 5: RESET FAIL");
    end
    reset = 1'b0;
    
    $display("%t ns\tRegisters Testbench Finished", $time);
    $stop;
end

endmodule
