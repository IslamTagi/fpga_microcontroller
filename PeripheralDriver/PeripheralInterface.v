/*
 Peripheral Interface
 ----------------------------
 By: Islam Mohamed, Ryan Jamal
 Date: 02.05.2025
 
 Description
 ------------
 Peripheral Interface, allowing for READ/WRITE operations to each peripheral in a memory mapped fashion

 Chip Parameters 
 ------------
 WORD_SIZE: functions on positive clock edge
 ADDRESS_SIZE: Size of memory generated (2^ADDRESS_SIZE words will be generated)
 
 clock: functions on positive clock edge
 reset: clears all buffers
 write_enable: sets if write data should be written to address
 write_data: data to write to register (if write_enable bit set)
 address: register to access for read/write
 read_data: data being returned from register
 dac_value: value going to DAC hardware
 timer_out: clock output from timer peripheral
 pwm_out: pwm duty cycle output from pwm peripheral
*/

module PeripheralInterface
#(
   parameter   WORD_SIZE = 8,
   parameter   ADDRESS_SIZE = 4,
   parameter   GPIO_SIZE = 4,
   parameter   LED_SIZE = 4,
   parameter   DAC_SIZE = 8,
   parameter   PWM_SIZE = 8,
   parameter   SCREEN_DATA_SIZE = 16
)
(  
    // sequential parameters
    input                       clock,
    input                       reset,
    
    // memory mappings
    input [ADDRESS_SIZE-1:0]    address,
    input                       write_enable,
    input [WORD_SIZE-1:0]       write_data,
    output [WORD_SIZE-1:0]      read_data,
    
    // PIN ASSIGNMENTS
    input  [GPIO_SIZE-1:0]      gpio_write,
    input  [15:0]               adc_input,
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
    
);

// define register array 
reg [WORD_SIZE-1:0] memory_block [0:(1<<ADDRESS_SIZE)-1]; // shift to allow for 2^ADDRESS_SIZE register blocks

/*---------- gpio -----------*/
localparam GPIO_BASE_ADDRESS     = 0;
localparam GPIO_READ_REG_OFFSET  = 0;
localparam GPIO_REG_NUM          = GPIO_READ_REG_OFFSET + 1; // last register

wire [WORD_SIZE-1:0]    gpio_read;

GPIOPeripheral
#(
    .GPIO_SIZE (GPIO_SIZE)
)
gpio_peripheral
(
    .gpio_input (gpio_write),
    .gpio_output  (gpio_read)
);

/*---------- led -----------*/
localparam LED_BASE_ADDRESS     = (GPIO_BASE_ADDRESS + GPIO_REG_NUM);
localparam LED_WRITE_REG_OFFSET = 0;
localparam LED_REG_NUM          = LED_WRITE_REG_OFFSET + 1; // last register

wire [LED_SIZE-1:0]    led_write  = memory_block[LED_BASE_ADDRESS+LED_WRITE_REG_OFFSET];
wire [LED_SIZE-1:0]    led_read;

GPIOPeripheral
#(
    .GPIO_SIZE (GPIO_SIZE)
)
led_peripheral
(
    .gpio_input (led_write),
    .gpio_output  (led_read)
);

/*---------- dac -----------*/
localparam DAC_BASE_ADDRESS     = (LED_BASE_ADDRESS + LED_REG_NUM);
localparam DAC_WRITE_REG_OFFSET = 0;
localparam DAC_REG_NUM          = DAC_WRITE_REG_OFFSET + 1; // last register

wire [DAC_SIZE-1:0]    dac_write  = memory_block[DAC_BASE_ADDRESS+DAC_WRITE_REG_OFFSET];
wire [DAC_SIZE-1:0]    dac_read;

DACPeripheral
#(
    .WORD_SIZE (DAC_SIZE)
)
dac_peripheral
(
    .write_value (dac_write),
    .read_value  (dac_read)
);

/*---------- adc -----------*/
localparam ADC_BASE_ADDRESS     = (DAC_BASE_ADDRESS + DAC_REG_NUM);
localparam ADC_READ_REG_OFFSET  = 0;
localparam ADC_REG_NUM          = ADC_READ_REG_OFFSET + 1; 

wire [3:0]    adc_read;

ADCPeripheral adc_peripheral
(
    .adc_input (adc_input),
    .adc_binary_output (adc_read)
);

/*---------- timer -----------*/
localparam TIMER_BASE_ADDRESS       = (ADC_BASE_ADDRESS + ADC_REG_NUM); // start at next address
localparam TIMER_CONTROL_REG_OFFSET = 0;
localparam TIMER_DIVIDER_REG_OFFSET = TIMER_CONTROL_REG_OFFSET + 1;
localparam TIMER_IMPULSE_REG_OFFSET = TIMER_DIVIDER_REG_OFFSET + 1;
localparam TIMER_LOAD_REG_OFFSET    = TIMER_IMPULSE_REG_OFFSET + 1;
localparam TIMER_TIMER_REG_OFFSET   = TIMER_LOAD_REG_OFFSET + 1;
localparam TIMER_REG_NUM            = TIMER_TIMER_REG_OFFSET + 1; // last register

// timer_control register
localparam TIMER_ENABLE_SIZE    = 1;
localparam TIMER_ENABLE_SHIFT   = 0;
localparam TIMER_RELOAD_SIZE    = 1;
localparam TIMER_RELOAD_SHIFT   = TIMER_ENABLE_SHIFT + TIMER_RELOAD_SIZE;
localparam TIMER_MODE_SIZE      = 1;
localparam TIMER_MODE_SHIFT     = TIMER_RELOAD_SHIFT + TIMER_MODE_SIZE;
localparam TIMER_SOURCE_SIZE    = 1;
localparam TIMER_SOURCE_SHIFT   = TIMER_MODE_SHIFT + TIMER_SOURCE_SIZE;
localparam TIMER_CONTROL_SIZE   = TIMER_ENABLE_SIZE + TIMER_RELOAD_SIZE + TIMER_MODE_SIZE + TIMER_SOURCE_SIZE;

// interface with peripheral
// inputs
wire                    timer_enable            = memory_block[TIMER_BASE_ADDRESS+TIMER_CONTROL_REG_OFFSET][TIMER_ENABLE_SHIFT];
wire                    timer_auto_reload       = memory_block[TIMER_BASE_ADDRESS+TIMER_CONTROL_REG_OFFSET][TIMER_RELOAD_SHIFT];
wire                    timer_mode_select       = memory_block[TIMER_BASE_ADDRESS+TIMER_CONTROL_REG_OFFSET][TIMER_MODE_SHIFT];
wire                    timer_source_select     = memory_block[TIMER_BASE_ADDRESS+TIMER_CONTROL_REG_OFFSET][TIMER_SOURCE_SHIFT];
wire [WORD_SIZE-1:0]    timer_divider_scalar    = memory_block[TIMER_BASE_ADDRESS+TIMER_DIVIDER_REG_OFFSET];
wire [WORD_SIZE-1:0]    timer_impulse_scalar    = memory_block[TIMER_BASE_ADDRESS+TIMER_IMPULSE_REG_OFFSET];
wire [WORD_SIZE-1:0]    timer_load_value        = memory_block[TIMER_BASE_ADDRESS+TIMER_LOAD_REG_OFFSET];

// outputs
wire [WORD_SIZE-1:0]    timer_value;
wire                    timer_zero_flag;
wire                    timer_clock_out;
wire                    timer_prescale_error;

TimerPeripheral
#(
    .WORD_SIZE (WORD_SIZE)
)
timer_peripheral
(
    // sync logic
    .clock  (clock),
    .reset  (reset),

    // register mapping
    .timer_enable   (timer_enable),
    .auto_reload    (timer_auto_reload),
    .mode_select    (timer_mode_select),
    .source_select  (timer_source_select),
    .divider_scalar (timer_divider_scalar),
    .impulse_scalar (timer_impulse_scalar),
    .load_value     (timer_load_value),
    .timer_value    (timer_value),

    // Output signals
    .zero_flag      (timer_zero_flag),
    .clock_out      (timer_clock_out),
    .prescale_error (timer_prescale_error)
);

/*---------- pwm -----------*/
localparam PWM_BASE_ADDRESS     = (TIMER_BASE_ADDRESS + TIMER_REG_NUM);
localparam PWM_DUTY_CYCLE_REG_OFFSET = 0;
localparam PWM_REG_NUM          = PWM_DUTY_CYCLE_REG_OFFSET + 1; // last register

wire [PWM_SIZE-1:0]    duty_cycle  = memory_block[PWM_BASE_ADDRESS+PWM_DUTY_CYCLE_REG_OFFSET];
wire                    pwm_pulse_out;


PulseWidthModulationGenerator
#(
    .PWM_SIZE (PWM_SIZE)
)
pwm_peripheral
(
    // inputs
    .clock          (clock),
    .reset          (reset),
    .impulse_in     (timer_clock_out),
    .duty_cycle     (duty_cycle),
    
    // output
    .pwm_out        (pwm_pulse_out)
);


/*---------- screen -----------*/
localparam DOUBLE_DIGIT_SIZE = 7;
wire [(2*WORD_SIZE)-1:0] dac_percentage;
wire [(2*WORD_SIZE)-1:0] adc_percentage;
wire [(2*WORD_SIZE)-1:0] pwm_percentage;
assign pwm_percentage = (duty_cycle * 100) / {PWM_SIZE{1'b1}};
assign dac_percentage = (dac_read * 100) / {DAC_SIZE{1'b1}};
assign adc_percentage = (adc_read * 100) / 4'b1111;

LT24Top
#(
    .GPIO_SIZE         (GPIO_SIZE),
    .LED_SIZE          (LED_SIZE),
    .DOUBLE_DIGIT_SIZE (DOUBLE_DIGIT_SIZE)
)
screen_display
(
    .clock          (clock),
    .global_reset   (reset),

    // peripheral data
    .gpio_input     (gpio_read),
    .led_input      (led_read),
    .timer_percentage (timer_value),
    .pwm_percentage (pwm_percentage),
    .dac_percentage (dac_percentage),
    .adc_percentage (adc_percentage),

    // screen pins
    .lt24_wr_n      (lt24_wr_n),
    .lt24_rd_n      (lt24_rd_n),
    .lt24_cs_n      (lt24_cs_n),
    .lt24_rs        (lt24_rs),
    .lt24_reset_n   (lt24_reset_n),
    .lt24_data      (lt24_data),
    .lt24_lcd_on    (lt24_lcd_on)
);

integer i;

always @ (posedge clock)
begin
    if (1'b1 == reset)
    begin
        for(i=0; i<= (1<<ADDRESS_SIZE)-1; i=i+1)
        begin
            memory_block[i] = {WORD_SIZE{1'b0}};
        end
    end
    else
    begin
        if (1'b1 == write_enable)
        begin
            memory_block[address] = write_data;
        end
    end
end

assign led_value = led_read;
assign dac_value = dac_read;
assign timer_out = timer_clock_out;
assign pwm_out = pwm_pulse_out;

// read output for peripheral data values meaning read values cannot be overwritten by register writes
assign read_data = reset ? {WORD_SIZE{1'b0}} :
                        ((GPIO_BASE_ADDRESS+GPIO_READ_REG_OFFSET) == address) ? gpio_read :
                        ((ADC_BASE_ADDRESS+ADC_READ_REG_OFFSET) == address) ? adc_read :
                        ((TIMER_BASE_ADDRESS+TIMER_TIMER_REG_OFFSET) == address) ? timer_value :
                        memory_block[address];

endmodule