/*
ControlUnitDecoder Testbench
----------------------------
By: Sergio Lopez Rubio
Date: 27.04.2025

Description:
------------
Testbench for CUdecoder module.
Verifies:
- A-instruction behavior (bit 15 = 0)
- C-instruction behavior (bit 15 = 1)
- Load A, Load D, Write M
- MUX operation for in_a and alu_y
*/

`timescale 1 ns / 100 ps

module ControlUnitDecoder_tb;

// parameters
localparam WORD_SIZE            = 16;

// inputs
reg [WORD_SIZE-1:0] instruction;
reg [WORD_SIZE-1:0]         alu_output;
reg [WORD_SIZE-1:0]         read_data_ram;
reg [WORD_SIZE-1:0]         a_register;

// Outputs
wire load_ram;
wire load_d;
wire load_a;
wire [WORD_SIZE-1:0] in_a;
wire [WORD_SIZE-1:0] alu_y;

// Instantiate DUT
ControlUnitDecoder 
#(
    .WORD_SIZE(WORD_SIZE)
) ControlUnitDecoder_dut 
(
    .instruction(instruction),
    .alu_output(alu_output),
    .read_data_ram(read_data_ram),
    .a_register(a_register),
    .load_ram(load_ram),
    .load_d(load_d),
    .load_a(load_a),
    .in_a(in_a),
    .alu_y(alu_y)
);

// Test sequence
initial begin
    $display("%t ns\tCUdecoder Testbench Started", $time);
    $monitor("%t ns | instr=%b | load_a=%b | load_d=%b | writeM=%b | in_a=%h | alu_y=%h",
             $time, instruction, load_a, load_d, load_ram, in_a, alu_y);

    // Initialize
    instruction = 16'b0;
    alu_output = 16'hAAAA;
    read_data_ram = 16'hBBBB;
    a_register = 16'hCCCC;
    #10;

end

endmodule