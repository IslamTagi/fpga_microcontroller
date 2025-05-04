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
- Loading A with in_a
- Loading D with ALUout
- Ensuring hold when load_a/load_d are 0
*/

`timescale 1 ns / 100 ps

module Registers_tb;

// Parameters
localparam WORD_SIZE = 16;

// Inputs
reg                         clock;
reg                         reset;
reg [WORD_SIZE-1:0]         in_a;
reg                         load_a;
reg [WORD_SIZE-1:0]         alu_output;
reg                         load_d;

// Outputs
wire [WORD_SIZE-1:0] a_register;
wire [WORD_SIZE-1:0] D_register;

// Instantiate DUT
Registers #(
    .WORD_SIZE(WORD_SIZE)
) Registers_dut (
    .clock(clock),
    .reset(reset),
    .in_a(in_a),
    .load_a(load_a),
    .a_register(a_register),
    .alu_output(alu_output),
    .load_d(load_d),
    .D_register(D_register)
);

// Clock generation
always #5 clock = ~clock;

initial begin
    $display("%t ns\tRegisters Testbench Started", $time);
    $monitor("%t ns | clock=%b | reset=%b | load_a=%b | load_d=%b | in_a=%d | alu_output=%d | A=%d | D=%d",
        $time, clock, reset, load_a, load_d, in_a, alu_output, a_register, D_register);

    // Init
    clock = 1'b0;
    reset = 1'b1;
    load_a = 1'b0;
    load_d = 1'b0;
    in_a =   1'b0;
    alu_output = 1'b0;
    #10;

    // TEST 1 - Reset
    #10;
    if (a_register == 1'b0 && D_register == 1'b0)
    begin
        $display("TEST 1: RESET SUCCESS");
    end
    else
    begin
        $display("TEST 1: RESET FAIL");
    end
    reset = 1'b0;
    
    // TEST 2 - Load A
    in_a = 16'hF00D;
    load_a = 1'b1;
    #10;
    if (a_register == 16'hF00D)
    begin
        $display("TEST 2: LOAD A SUCCESS");
    end
    else
    begin
        $display("TEST 2: LOAD A FAIL");
    end
    load_a = 1'b0;
    
    // TEST 3 - Load D
    alu_output = 16'hFE05;
    load_d = 1'b1;
    #10;
    load_d = 1'b0;
    if (D_register == 16'hFE05) 
    begin
        $display("TEST 3: LOAD D SUCCESS");
    end
    else
    begin
        $display("TEST 3: LOAD D FAIL");
    end
        
    // TEST 4 - Hold A and D
    in_a = 16'hAAAA;
    alu_output = 16'hBBBB;
    #10;
    if (a_register == 16'h1234 && D_register == 16'h00FF) 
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
    if (a_register == 1'b0 && D_register == 1'b0)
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
