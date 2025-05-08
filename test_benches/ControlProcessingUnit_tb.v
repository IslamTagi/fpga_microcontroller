/*
ControlProcessingUnit Testbench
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

module ControlProcessingUnit_tb;

 // parameters
localparam WORD_SIZE         = 16;
localparam ADDRESS_SIZE      = 5;
//inputs
reg clock;
reg reset;

//ram and rom interfaz
reg  [WORD_SIZE-1:0] instruction;
reg  [WORD_SIZE-1:0] read_data_ram;

// Outputs
wire [ADDRESS_SIZE-1:0]    address_ram;
wire                    load_ram;
wire [WORD_SIZE-1:0]    write_data_ram;
wire [ADDRESS_SIZE-1:0] address_rom;
wire                    pc_held;

wire [WORD_SIZE-1:0]    a_register;
wire [WORD_SIZE-1:0]    d_register;
wire [WORD_SIZE-1:0]    ram_register;
// Instantiate the CPU
ControlProcessingUnit 
#(
    .WORD_SIZE(WORD_SIZE)
) 
ControlProcessingUnit_dut 
(
    .clock          (clock),
    .reset          (reset),
    .instruction    (instruction),
    .read_data_ram  (read_data_ram),
    .address_ram    (address_ram),
    .load_ram       (load_ram),
    .write_data_ram (write_data_ram),
    .address_rom    (address_rom),
    .pc_held        (pc_held),
    .a_register     (a_register),
    .d_register     (d_register),
    .ram_register   (ram_register)

);

always #5 clock = ~clock;


initial
begin
    $display("ControlProcessingUnit Sim Started");
    $monitor("%t | clock: %b, reset: %b, instruction: %d, read_data_ram: %d, address_ram: %d, load_ram: %b, write_data_ram: %d, address_rom: %d, pc_held: %b, a_register: %d, d_register: %d, ram_register: %d", 
              $time, clock, reset, instruction, read_data_ram, address_ram, load_ram, 
              write_data_ram, address_rom, pc_held, a_register, d_register, ram_register );
    //initial inputs          
    clock = 1'b1;
    reset = 1'b1;
    instruction = 1'b0;
    read_data_ram = 1'b0;

    #10 
    reset = 1'b0;
    
    //Test 1: A-instruction -> @5
    instruction = 16'h0080;   
    #10;
    
    // Test 2: C-instruction -> D = A
    instruction = 16'hEC10;
    #10;
    
    // Test 3: A-instruction -> @10
    instruction = 16'h000A;
    #10;

    // Test 4: C-instruction -> M = D
    //instruction = 16'hE608;
    instruction = 16'hE308;
    #10;
		
	$display("%t ns\tCUjump Simulation Finished", $time);
	$stop;
	end

endmodule