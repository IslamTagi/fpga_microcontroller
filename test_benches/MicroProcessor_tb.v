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
localparam WORD_SIZE         = 16;
localparam ADDRESS_SIZE      = 5;
//inputs
reg clock;
reg reset;

//ram and rom interfaz
reg  [WORD_SIZE-1:0] instruction;
reg  [WORD_SIZE-1:0] read_data_RAM;

// Outputs
wire [WORD_SIZE-2:0]    address_RAM;
wire                    write_enable_RAM;
wire [WORD_SIZE-1:0]    write_data_RAM;
wire [ADDRESS_SIZE-1:0] address_ROM;
wire                    pc_held;

// Instantiate the CPU
MicroProcessor 
#(
    .WORD_SIZE(WORD_SIZE),
    .ADDRESS_SIZE(ADDRESS_SIZE)
) 
MicroProcessor_dut 
(
    .clock(clock),
    .reset(reset),
    .instruction(instruction),
    .read_data_RAM(read_data_RAM),
    .address_RAM(address_RAM),
    .write_enable_RAM(write_enable_RAM),
    .write_data_RAM(write_data_RAM),
    .address_ROM(address_ROM),
    .pc_held(pc_held)
);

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
    

    #10 
    reset = 1'b0;
    
    //Test 1: A-instruction (load A = 5)
    instruction = 16'b0000000000000101; // @5
    #10;
    
    // Test 2: C-instruction → D = A + 1 (ALU does D = A + 1)
    // ALU control bits: zx=0, nx=0, zy=1, ny=0, f=1, no=0 → 011111 + control = 0xEC10
    instruction = 16'b1110110111001000; // comp: A+1; dest: D
    #10;
    
    // D = A + 1 → comp = A+1, dest = D
    instruction = 16'b1110110111001000;
    #10;

    // D;JGT → jump if D > 0
    instruction = 16'b1110001100000001;
    #10;

    // M = D → write D to RAM[A]
    instruction = 16'b1110001100001000;
    #10;
		
	$display("%t ns\tCUjump Simulation Finished", $time);
	$stop;
	end

endmodule