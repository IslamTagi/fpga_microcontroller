/*
CUdecoder Testbench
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
- MUX operation for inA and out_to_ALU
*/

`timescale 1 ns / 100 ps

module CUdecoder_tb;

// parameters
localparam INSTRUCTION_WIDTH    = 16;
localparam WORD_SIZE            = 16;

// inputs
reg [INSTRUCTION_WIDTH-1:0] instruction;
reg [WORD_SIZE-1:0]         computed_output_ALU;
reg [WORD_SIZE-1:0]         read_data_RAM;
reg [WORD_SIZE-1:0]         A_register;

// Outputs
wire write_enable_RAM;
wire loadD;
wire loadA;
wire [WORD_SIZE-1:0] inA;
wire [WORD_SIZE-1:0] out_to_ALU;

// Instantiate DUT
CUdecoder #(
    .INSTRUCTION_WIDTH(INSTRUCTION_WIDTH),
    .WORD_SIZE(WORD_SIZE)
) CUdecoder_dut (
    .instruction(instruction),
    .computed_output_ALU(computed_output_ALU),
    .read_data_RAM(read_data_RAM),
    .A_register(A_register),
    .write_enable_RAM(write_enable_RAM),
    .loadD(loadD),
    .loadA(loadA),
    .inA(inA),
    .out_to_ALU(out_to_ALU)
);

// Test sequence
initial begin
    $display("%t ns\tCUdecoder Testbench Started", $time);
    $monitor("%t ns | instr=%b | loadA=%b | loadD=%b | writeM=%b | inA=%h | out_to_ALU=%h",
             $time, instruction, loadA, loadD, write_enable_RAM, inA, out_to_ALU);

    // Initialize
    instruction = 16'b0;
    computed_output_ALU = 16'hAAAA;
    read_data_RAM = 16'hBBBB;
    A_register = 16'hCCCC;
    #10;

end

endmodule