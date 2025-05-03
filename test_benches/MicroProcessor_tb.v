/*
MicroProcessor Testbench
----------------------------
By: Sergio Lopez Rubio
Date: 02.05.2025

Description
------------
Simulate reset and initial clock
Load a value into A-register (A-instruction)
Perform a simple computation (e.g., D = A + 1)
Simulate a jump
*/

`timescale 1 ns/100 ps

module MicroProcessor_tb;

 // parameters
localparam INSTRUCTION_WIDTH = 16;
localparam WORD_SIZE         = 16;
localparam ADDRESS_SIZE      = 5;
//inputs
reg clock;
reg reset;

//ram and rom interfaz
reg  [INSTRUCTION_WIDTH-1:0] instruction;
reg  [WORD_SIZE-1:0]         read_data_RAM;

// alu control
reg [1:0] zero_input;
reg [1:0] negate_input;
reg       function_switch;
reg       negate_output;

// Outputs
wire [WORD_SIZE-2:0]    address_RAM;
wire                    write_enable_RAM;
wire [WORD_SIZE-1:0]    write_data_RAM;
wire [ADDRESS_SIZE-1:0] address_ROM;
wire                    pc_held;

// Instantiate the CPU
MicroProcessor 
#(
    .INSTRUCTION_WIDTH(INSTRUCTION_WIDTH),
    .WORD_SIZE(WORD_SIZE),
    .ADDRESS_SIZE(ADDRESS_SIZE)
) 
MicroProcessor_dut 
(
    .clock(clock),
    .reset(reset),
    .instruction(instruction),
    .read_data_RAM(read_data_RAM),
    .zero_input(zero_input),
    .negate_input(negate_input),
    .function_switch(function_switch),
    .negate_output(negate_output),
    .address_RAM(address_RAM),
    .write_enable_RAM(write_enable_RAM),
    .write_data_RAM(write_data_RAM),
    .address_ROM(address_ROM),
    .pc_held(pc_held)
);

// Clock generation
always #5 clock = ~clock;


initial
begin
    $display("MicroProcessor Sim Started");
    $monitor("%t | PC: %d | Inst: %b | A-RAM Addr: %d | writeM: %b | writeData: %d", 
              $time, address_ROM, instruction, address_RAM, write_enable_RAM, write_data_RAM);
    //initial inputs          
    clock = 1'b0;
    reset = 1'b1;
    instruction = 1'b0;
    read_data_RAM = 1'b0;
    zero_input = 2'b00;
    negate_input = 2'b00;
    function_switch = 1'b1; // Use add
    negate_output = 1'b0;

    #10 
    reset = 1'b0;

    // TEST 1: A-instruction @5 which is load 5 into A-register
    instruction = 16'b0000000000000101; 
    #10;

		
	$display("%t ns\tCUjump Simulation Finished", $time);
	$stop;
	end

endmodule