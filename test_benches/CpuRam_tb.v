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

module CpuRam_tb;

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
wire [ADDRESS_SIZE-1:0]     address_ram;
wire                        load_ram;
wire [WORD_SIZE-1:0]        write_data_ram;
wire [ADDRESS_SIZE-1:0]     address_rom;
wire                        pc_held;

wire [WORD_SIZE-1:0]        a_register;
wire [WORD_SIZE-1:0]        d_register;
wire [WORD_SIZE-1:0]        m_register;
wire  [WORD_SIZE-1:0]       current_instruction;
// Instantiate the CPU
CpuRam cpu_ram_dut 
(
    .clock  (clock),
    .reset  (reset),
    
    // ROM 
    .instruction_word (instruction),
    .address_rom    (address_rom),

    // PIN ASSIGNMENTS
    // .gpio_write     ,
    // output [LED_SIZE-1:0]           led_value,
    // output [DAC_SIZE-1:0]           dac_value,
    // output                          timer_out,

    // PIN ASSIGNMENTS - SCREEN
    // output                          lt24_wr_n,
    // output                          lt24_rd_n,
    // output                          lt24_cs_n,
    // output                          lt24_rs,
    // output                          lt24_reset_n,
    // output [SCREEN_DATA_SIZE-1:0]   lt24_data,
    // output                          lt24_lcd_on,

    //debugging
    .ram_address (address_ram),
    .a_register (a_register),
    .d_register (d_register),
    .m_register (m_register),
    .current_instruction (current_instruction)
);

always #5 clock = ~clock;


initial
begin
    $display("ControlProcessingUnit Sim Started");
    $monitor("%t | clock: %b, reset: %b, instruction: %d, address_rom: %d, a_register: %d, d_register: %d, address_ram:%d, m_register: %d", 
              $time, clock, reset, instruction, address_rom, a_register, d_register, address_ram, m_register);
    //initial inputs          
    clock = 1'b1;
    reset = 1'b1;
    instruction = 0;

    #10;
    reset = 1'b0;
    instruction = 16'h0002;
    $display("@2");
    #10;
    instruction = 16'hec10;
    $display("D=A");
    #10;
    instruction = 16'h000a;
    $display("@LED_WRITE_REG");
    #10;
    instruction = 16'he308;
    $display("M=D");
    #10;
    instruction = 16'h0003;
    $display("@3");
    #10;
    instruction = 16'hec10;
    $display("D=A");
    #10;
    instruction = 16'h000c;
    $display("@DAC_WRITE_REG");
    #10;
    instruction = 16'he308;
    $display("M=D");
    #10;
    instruction = 16'h000c;
    $display("(LOOP)");
    $display("@DAC_WRITE_REG");
    #10;
    instruction = 16'hfdc8;
    $display("M=M+1");
    #10;
    instruction = 16'hfc10;
    $display("D=M");
    #10;
    instruction = 16'h000a;
    $display("@10");
    #10;
    instruction = 16'he1d0;
    $display("D=A-D");
    #10;
    instruction = 16'h0008;
    $display("@LOOP");
    #10;
    instruction = 16'he301;
    $display("D;JGT");
    #10;
    instruction = 16'h000a;
    $display("@LED_WRITE_REG");
    #10;
    instruction = 16'hfdc8;
    $display("M=M+1");
    #10;

    $display("%t ns\tCUjump Simulation Finished", $time);
    $stop;
    end

endmodule