/*
MicroController
-----------------
By: Sergio Lopez Rubio
Date: 04.05.2025

Description
------------
Top level module for the Hack Computer. This module instantiates the CPU and RAM modules, and connects them together.
It also handles the memory mapping for the peripherals and the ROM.

Chip Parameters
------------
TODO: Add all parameters here

*/


//Calculates ceil(log2(x))
//Source: ELEC5566 Module Material
`define CLOG2(x) \
    (x <= 2) ? 1 : \
    (x <= 4) ? 2 : \
    (x <= 8) ? 3 : \
    (x <= 16) ? 4 : \
    (x <= 32) ? 5 : \
    (x <= 64) ? 6 : \
    (x <= 128) ? 7 : \
    (x <= 256) ? 8 : \
    (x <= 512) ? 9 : \
    (x <= 1024) ? 10 : \
    (x <= 2048) ? 11 : \
    (x <= 4096) ? 12 : \
    (x <= 8192) ? 13 : \
    (x <= 16384) ? 14 : \
    (x <= 32768) ? 15 : \
    (x <= 65536) ? 16 : \
    (x <= 131072) ? 17 : \
    (x <= 262144) ? 18 : \
    (x <= 524288) ? 19 : \
    (x <= 1048576) ? 20 : \
    (x <= 2097152) ? 21 : \
    (x <= 4194304) ? 22 : \
    (x <= 8388608) ? 23 : \
    (x <= 16777216) ? 24 : \
    -1
 
`define RAM_TOTAL_SIZE (`CLOG2(2**GENERAL_MEMORY_ADDRESS_SIZE + 2**PERIPHERALS_ADDRESS_SIZE))

module MicroController
#(
    // memory sizes
    parameter WORD_SIZE = 16,
    parameter GENERAL_MEMORY_ADDRESS_SIZE = 3,
    parameter PERIPHERALS_ADDRESS_SIZE = 4,
    parameter ROM_ADDRESS_SIZE = 6,

    // peripheral sizes
    parameter GPIO_SIZE = 4,
    parameter LED_SIZE  = 2,
    parameter DAC_SIZE= 4,
    parameter PWM_SIZE= 15,
    parameter SCREEN_DATA_SIZE = 16
)
(
    input clock,
    input reset,

    // PIN ASSIGNMENTS
    input  [GPIO_SIZE-1:0]      gpio_write,
    input  [7:0]                adc_input,
    output [LED_SIZE-1:0]       led_value,
    output [DAC_SIZE-1:0]       dac_value,
    output                      timer_out,
    output                      pwm_out,

    // PIN ASSIGNMENTS - SCREEN
    output                          lt24_wr_n,
    output                          lt24_rd_n,
    output                          lt24_cs_n,
    output                          lt24_rs,
    output                          lt24_reset_n,
    output [SCREEN_DATA_SIZE-1:0]   lt24_data,
    output                          lt24_lcd_on

    //debugging
    // output [ROM_ADDRESS_SIZE-1:0]   pc_count,
    // output [WORD_SIZE-1:0]          a_register,
    // output [WORD_SIZE-1:0]          d_register,
    // output [WORD_SIZE-1:0]          m_register,
    // output [WORD_SIZE-1:0]          current_instruction
);


// ========== RAM ==========
wire    [`RAM_TOTAL_SIZE-1:0]       address_ram;
wire                                overflow_flag;
wire    [WORD_SIZE-1:0]             read_data_ram;
wire                                load_ram;
wire    [WORD_SIZE-1:0]             write_data_ram;

// ======= CPU ==========
wire    [WORD_SIZE-1:0]             instruction_word;
wire    [ROM_ADDRESS_SIZE-1:0]      address_rom;
wire                                pc_held;

//debugging
// assign pc_count = address_rom;
// assign current_instruction = instruction_word;

ReadOnlyMemory
#(
    .WORD_SIZE      (WORD_SIZE),
    .ADDRESS_SIZE   (ROM_ADDRESS_SIZE)
)
rom
(
    .address        (address_rom),
    .read_data      (instruction_word)
);

ControlProcessingUnit
#(
    .WORD_SIZE          (WORD_SIZE),
    .ROM_ADDRESS_SIZE   (ROM_ADDRESS_SIZE),
    .RAM_ADDRESS_SIZE   (`RAM_TOTAL_SIZE) 
)
cpu
(
    .clock              (clock),
    .reset              (reset),

    // input from RAM & ROM
    .instruction        (instruction_word),
    .read_data_ram      (read_data_ram),

    // outputs
    .address_ram        (address_ram),
    .load_ram           (load_ram),
    .write_data_ram     (write_data_ram),
    .address_rom        (address_rom),
    .pc_held            (pc_held)

    // debugging
    // .a_register_out     (a_register),
    // .d_register_out     (d_register),
    // .ram_register_out   (m_register)
);

RandomAccessMemory
#(
    .WORD_SIZE(WORD_SIZE),
    .GENERAL_MEMORY_ADDRESS_SIZE(GENERAL_MEMORY_ADDRESS_SIZE),
    .PERIPHERALS_ADDRESS_SIZE(PERIPHERALS_ADDRESS_SIZE),

    .GPIO_SIZE          (GPIO_SIZE),
    .LED_SIZE           (LED_SIZE),
    .DAC_SIZE           (DAC_SIZE),
    .PWM_SIZE           (PWM_SIZE)
)
ram
(
    .clock          (clock),
    .reset          (reset),
    
    // general interface
    .address        (address_ram),
    .write_enable   (load_ram),
    .write_data     (write_data_ram),
    .read_data      (read_data_ram),
    .overflow_flag  (overflow_flag),
    
    //peripheral pins
    .gpio_write     (gpio_write),
    .adc_input      (adc_input),
    .led_value      (led_value),
    .dac_value      (dac_value),
    .timer_out      (timer_out),
    .pwm_out        (pwm_out),

    //screen pins
    .lt24_wr_n      (lt24_wr_n),
    .lt24_rd_n      (lt24_rd_n),
    .lt24_cs_n      (lt24_cs_n),
    .lt24_rs        (lt24_rs),
    .lt24_reset_n   (lt24_reset_n),
    .lt24_data      (lt24_data),
    .lt24_lcd_on    (lt24_lcd_on)
);


endmodule