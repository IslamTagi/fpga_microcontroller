/*
 LT24 Top
 ------------------------
 By: Abdelkarim Deesi
 Date: 08.04.2025

 Description
 -----------------
 This module is designed to call the LT24SpriteDisplay module and display
 images/sprites where I position them on the display.
 
 Chip Parameters 
 ------------
 GPIO_SIZE: number of input pins
 LED_SIZE: number of led pins
 DOUBLE_DIGIT_SIZE: width necessary to display number (0-99% for this case)
 
 clock: functions on positive clock edge
 global_reset: resets the screen to default setting
 gpio_input: changes the state of sprite that is displayed. some sprites do not require this
 led_input: changes the state of sprite that is displayed. some sprites do not require this
 timer_clock: changes the state of sprite that is displayed. some sprites do not require this
 dac_percentage: stores value to be displayed as a digit for DAC
 pwm_percentage: stores value to be displayed as a digit for PWM
 adc_percentage: stores value to be displayed as a digit for ADC
 
 lt24_wr_n: tells the screen to save new data
 lt24_rd_n: tells the screen to send back data
 lt24_cs_n: turns communication with the screen on or off
 lt24_rs: tells the screen if we're sending a command or actual image data
 lt24_reset_n: resets the screen
 lt24_data: the actual data (colours, commands etc.) being sent to the screen
 lt24_lcd_on: enable backlight
 */
 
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
    -1 //This one will trigger compiler error.

module LT24Top
#(
    parameter GPIO_SIZE = 4,
    parameter LED_SIZE = 2,
    parameter DOUBLE_DIGIT_SIZE = 7
)
(
    input clock,
    input global_reset,
    input [GPIO_SIZE:0] gpio_input,
    input [LED_SIZE:0]  led_input,
    input timer_clock,
    input [DOUBLE_DIGIT_SIZE-1:0] timer_percentage,
    input [DOUBLE_DIGIT_SIZE-1:0] dac_percentage,
    input [DOUBLE_DIGIT_SIZE-1:0] pwm_percentage,
    input [DOUBLE_DIGIT_SIZE-1:0] adc_percentage,
    
    output             lt24_wr_n,
    output             lt24_rd_n,
    output             lt24_cs_n,
    output             lt24_rs,
    output             lt24_reset_n,
    output [     15:0] lt24_data,
    output             lt24_lcd_on
);

// lcd display
localparam LCD_WIDTH    = 240;
localparam LCD_HEIGHT   = 320;

localparam X_COUNTER_REGISTER_WIDTH = 8;
localparam Y_COUNTER_REGISTER_WIDTH = 9;

// sprite positions and properties (x must be under 240, y must be under 320)
localparam MICROCONTROLLER_X_1 = 76;
localparam MICROCONTROLLER_Y_1 = 60; 

localparam PINS_X_1 = 48;
localparam PINS_X_2 = 169;
localparam PINS_Y_1 = 49;
localparam PIN_DIGIT_Y_OFFSET = 32;
localparam PINS_Y_2 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 1;
localparam PINS_Y_3 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 2;
localparam PINS_Y_4 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 3;
localparam PINS_Y_5 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 4;
localparam PINS_Y_6 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 5;
localparam PINS_Y_7 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 6;

localparam DIGITS_X_2_COLUMN_1 = 170;
localparam DIGITS_X_2_COLUMN_2 = 181;
localparam DIGITS_X_2_COLUMN_3 = 193;
localparam DIGITS_Y_1 = 54;
localparam DIGITS_Y_2 = DIGITS_Y_1 + PIN_DIGIT_Y_OFFSET * 1;
localparam DIGITS_Y_3 = DIGITS_Y_1 + PIN_DIGIT_Y_OFFSET * 2;
localparam DIGITS_Y_4 = DIGITS_Y_1 + PIN_DIGIT_Y_OFFSET * 3;

localparam BACKGROUND_X_2 = 168;
localparam BACKGROUND_Y_1 = 50;
localparam BACKGROUND_Y_OFFSET = 32;
localparam BACKGROUND_Y_2 = BACKGROUND_Y_1 + BACKGROUND_Y_OFFSET * 1;
localparam BACKGROUND_Y_3 = BACKGROUND_Y_1 + BACKGROUND_Y_OFFSET * 2;
localparam BACKGROUND_Y_4 = BACKGROUND_Y_1 + BACKGROUND_Y_OFFSET * 3;

// sprite names for IMAGE_SELECTOR
localparam MICROCONTROLLER_SPRITE = 1;
localparam GPIO_ON_OFF_SPRITE = 2;
localparam POWER_3V_SPRITE = 3;
localparam POWER_5V_SPRITE = 4;
localparam GND_PIN_SPRITE = 5;
localparam DIGIT_SPRITE = 6;
localparam PWM_BACK_SPRITE = 7;
localparam DAC_BACK_SPRITE = 8;
localparam ADC_BACK_SPRITE = 9;
localparam TIMER_BACK_SPRITE = 10;
localparam LED_ON_OFF_SPRITE = 11;

localparam SYMBOL_PERCENT = 10;

localparam SPRITE_INSTANCE = 26; // update based on the number of sprites, it is always X+1 of sprite_pixel[X]

// size of sprite_pixel and update_pixel must match sprite instances
wire [15:0] sprite_pixel [SPRITE_INSTANCE-1:0];
wire [SPRITE_INSTANCE-1:0]  update_pixel;
wire        reset_app;
wire        pixel_ready;
wire        pixel_write;
wire [15:0] pixel_data;
wire [7:0]  x_address;
wire [8:0]  y_address;
wire [7:0] x_count;
wire [8:0] y_count;
wire y_count_enable = pixel_ready && (x_count == (LCD_WIDTH-1));

localparam SINGLE_DIGIT_SIZE = 4;
wire [SINGLE_DIGIT_SIZE-1:0] dac_tens = dac_percentage / 10;
wire [SINGLE_DIGIT_SIZE-1:0] dac_ones = dac_percentage % 10;
wire [SINGLE_DIGIT_SIZE-1:0] pwm_tens = pwm_percentage / 10;
wire [SINGLE_DIGIT_SIZE-1:0] pwm_ones = pwm_percentage % 10;
wire [SINGLE_DIGIT_SIZE-1:0] adc_tens = adc_percentage / 10;
wire [SINGLE_DIGIT_SIZE-1:0] adc_ones = adc_percentage % 10;
wire [SINGLE_DIGIT_SIZE-1:0] timer_tens = timer_percentage / 10;
wire [SINGLE_DIGIT_SIZE-1:0] timer_ones = timer_percentage % 10;

// instantiate display module
LT24Display
#(
    .WIDTH       (LCD_WIDTH  ),
    .HEIGHT      (LCD_HEIGHT ),
    .CLOCK_FREQ  (50000000   )
) 
lcd_display 
(
    // clock and reset in
    .clock       (clock      ),
    .globalReset (global_reset),
    
    // reset for user logic
    .resetApp    (reset_app     ),
    
    // pixel interface
    .xAddr       (x_count      ),
    .yAddr       (y_count      ),
    .pixelData   (pixel_data  ),
    .pixelWrite  (pixel_write),
    .pixelReady  (pixel_ready ),
    
    // use pixel addressing mode
    .pixelRawMode(1'b0       ),
    
    // unused command interface
    .cmdData     (8'b0       ),
    .cmdWrite    (1'b0       ),
    .cmdDone     (1'b0       ),
    .cmdReady    (           ),
    
    // display connections
    .LT24Wr_n    (lt24_wr_n   ),
    .LT24Rd_n    (lt24_rd_n   ),
    .LT24CS_n    (lt24_cs_n   ),
    .LT24RS      (lt24_rs     ),
    .LT24Reset_n (lt24_reset_n),
    .LT24Data    (lt24_data   ),
    .LT24LCDOn   (lt24_lcd_on  )
);

// begin x counter to be used in LT24SpriteDisplay
CounterNBit
#(
    .WIDTH          (X_COUNTER_REGISTER_WIDTH),
    .MAX_VALUE      (LCD_WIDTH-1)
) 
x_counter 
(
    .clock          (clock     ),
    .reset          (reset_app  ),
    .enable         (pixel_ready),
    .count_value    (x_count    )
);

// begin y counter to be used in LT24SpriteDisplay
CounterNBit
#(
    .WIDTH          (Y_COUNTER_REGISTER_WIDTH),
    .MAX_VALUE      (LCD_HEIGHT-1)
) 
y_counter 
(
    .clock          (clock     ),
    .reset          (reset_app  ),
    .enable         (y_count_enable),
    .count_value    (y_count    )
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (MICROCONTROLLER_SPRITE),
    .X_BEGIN         (MICROCONTROLLER_X_1),
    .Y_BEGIN         (MICROCONTROLLER_Y_1)
) 
microcontroller_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (), // empty as the image does not change
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[0]),
    .pixel_data     (sprite_pixel[0]),
    .x_address      (x_count),
    .y_address      (y_count)
);

 
LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (POWER_3V_SPRITE),
    .X_BEGIN         (PINS_X_1),
    .Y_BEGIN         (PINS_Y_1)
) 
power_3v_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[1]),
    .pixel_data     (sprite_pixel[1]),
    .x_address      (x_count),
    .y_address      (y_count)

);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (POWER_5V_SPRITE),
    .X_BEGIN         (PINS_X_1),
    .Y_BEGIN         (PINS_Y_2)
) 
power_5v_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[2]),
    .pixel_data     (sprite_pixel[2]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (GND_PIN_SPRITE),
    .X_BEGIN         (PINS_X_1),
    .Y_BEGIN         (PINS_Y_3)
) 
gnd_pin_sprite_1
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[3]),
    .pixel_data     (sprite_pixel[3]),
    .x_address      (x_count),
    .y_address      (y_count)

);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (GND_PIN_SPRITE),
    .X_BEGIN         (PINS_X_1),
    .Y_BEGIN         (PINS_Y_4)
) 
gnd_pin_sprite_2
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[4]),
    .pixel_data     (sprite_pixel[4]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (LED_ON_OFF_SPRITE),
    .X_BEGIN         (PINS_X_1),
    .Y_BEGIN         (PINS_Y_5)
) 
led_sprite_1
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (led_input[0]),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[5]),
    .pixel_data     (sprite_pixel[5]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (GPIO_ON_OFF_SPRITE),
    .X_BEGIN         (PINS_X_1),
    .Y_BEGIN         (PINS_Y_6)
) 
gpio_sprite_1
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (~gpio_input[3]), // inverted becuase KEY_BUTTONs go LOW when pressed
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[6]),
    .pixel_data     (sprite_pixel[6]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (GPIO_ON_OFF_SPRITE),
    .X_BEGIN         (PINS_X_1),
    .Y_BEGIN         (PINS_Y_7)
) 
gpio_sprite_2
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (~gpio_input[2]), // inverted becuase KEY_BUTTONs go LOW when pressed
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[7]),
    .pixel_data     (sprite_pixel[7]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (GPIO_ON_OFF_SPRITE),
    .X_BEGIN         (PINS_X_2),
    .Y_BEGIN         (PINS_Y_7)
) 
gpio_sprite_3
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (~gpio_input[1]), // inverted becuase KEY_BUTTONs go LOW when pressed
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[8]),
    .pixel_data     (sprite_pixel[8]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (GPIO_ON_OFF_SPRITE),
    .X_BEGIN         (PINS_X_2),
    .Y_BEGIN         (PINS_Y_6)
) 
gpio_sprite_4
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (~gpio_input[0]), // inverted becuase KEY_BUTTONs go LOW when pressed
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[9]),
    .pixel_data     (sprite_pixel[9]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (LED_ON_OFF_SPRITE),
    .X_BEGIN         (PINS_X_2),
    .Y_BEGIN         (PINS_Y_5)
) 
led_sprite_2
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (led_input[1]),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[10]),
    .pixel_data     (sprite_pixel[10]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_1),
    .Y_BEGIN         (DIGITS_Y_4)
) 
timer_tens_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (timer_tens),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[11]),
    .pixel_data     (sprite_pixel[11]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_2),
    .Y_BEGIN         (DIGITS_Y_4)
) 
timer_ones_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (timer_ones),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[12]),
    .pixel_data     (sprite_pixel[12]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (TIMER_BACK_SPRITE),
    .X_BEGIN         (BACKGROUND_X_2),
    .Y_BEGIN         (BACKGROUND_Y_4)
) 
timer_back_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[13]),
    .pixel_data     (sprite_pixel[13]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_1),
    .Y_BEGIN         (DIGITS_Y_3)
) 
dac_tens_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (dac_tens),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[14]),
    .pixel_data     (sprite_pixel[14]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_2),
    .Y_BEGIN         (DIGITS_Y_3)
) 
dac_ones_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (dac_ones),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[15]),
    .pixel_data     (sprite_pixel[15]),
    .x_address      (x_count),
    .y_address      (y_count)
);


LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_3),
    .Y_BEGIN         (DIGITS_Y_3)
) 
dac_percentage_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (SYMBOL_PERCENT),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[16]),
    .pixel_data     (sprite_pixel[16]),
    .x_address      (x_count),
    .y_address      (y_count)
);


LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DAC_BACK_SPRITE),
    .X_BEGIN         (BACKGROUND_X_2),
    .Y_BEGIN         (BACKGROUND_Y_3)
) 
dac_back_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[17]),
    .pixel_data     (sprite_pixel[17]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_1),
    .Y_BEGIN         (DIGITS_Y_2)
) 
pwm_tens_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (pwm_tens),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[18]),
    .pixel_data     (sprite_pixel[18]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_2),
    .Y_BEGIN         (DIGITS_Y_2)
) 
pwm_ones_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (pwm_ones),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[19]),
    .pixel_data     (sprite_pixel[19]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_3),
    .Y_BEGIN         (DIGITS_Y_2)
) 
pwm_percentage_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (SYMBOL_PERCENT),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[20]),
    .pixel_data     (sprite_pixel[20]),
    .x_address      (x_count),
    .y_address      (y_count)
);


LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (PWM_BACK_SPRITE),
    .X_BEGIN         (BACKGROUND_X_2),
    .Y_BEGIN         (BACKGROUND_Y_2)
) 
pwm_back_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[21]),
    .pixel_data     (sprite_pixel[21]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_1),
    .Y_BEGIN         (DIGITS_Y_1)
) 
adc_tens_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (adc_tens),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[22]),
    .pixel_data     (sprite_pixel[22]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_2),
    .Y_BEGIN         (DIGITS_Y_1)
) 
adc_ones_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (adc_ones),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[23]),
    .pixel_data     (sprite_pixel[23]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (DIGIT_SPRITE),
    .X_BEGIN         (DIGITS_X_2_COLUMN_3),
    .Y_BEGIN         (DIGITS_Y_1)
) 
adc_percentage_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (SYMBOL_PERCENT),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[24]),
    .pixel_data     (sprite_pixel[24]),
    .x_address      (x_count),
    .y_address      (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (ADC_BACK_SPRITE),
    .X_BEGIN         (BACKGROUND_X_2),
    .Y_BEGIN         (BACKGROUND_Y_1)
) 
adc_back_sprite
(
    .clock          (clock),
    .global_reset   (global_reset),
    .reset_app      (reset_app),
    .image_value    (),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[25]),
    .pixel_data     (sprite_pixel[25]),
    .x_address      (x_count),
    .y_address      (y_count)
);

assign pixel_write = &update_pixel;
assign pixel_data = sprite_pixel[0] &
                    sprite_pixel[1] &
                    sprite_pixel[2] &
                    sprite_pixel[3] & 
                    sprite_pixel[4] &
                    sprite_pixel[5] & 
                    sprite_pixel[6] &
                    sprite_pixel[7] & 
                    sprite_pixel[8] &
                    sprite_pixel[9] &
                    sprite_pixel[10] & 
                    sprite_pixel[11] &
                    sprite_pixel[12] & 
                    sprite_pixel[13] &
                    sprite_pixel[14] &
                    sprite_pixel[15] &
                    sprite_pixel[16] &
                    sprite_pixel[17] &
                    sprite_pixel[18] &
                    sprite_pixel[19] &
                    sprite_pixel[20] &
                    sprite_pixel[21] &
                    sprite_pixel[22] &
                    sprite_pixel[23] &
                    sprite_pixel[24] &
                    sprite_pixel[25];
endmodule