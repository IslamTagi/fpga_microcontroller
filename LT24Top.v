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
 clock: functions on positive clock edge
 global_reset: resets the screen to default setting
 image_input: changes the state of sprite that is displayed. some sprites do not require this
 double_digit_value: stores value to be displayed as a digit
 
 lt24_wr_n: tells the screen to save new data
 lt24_rd_n: tells the screen to send back data
 lt24_cs_n: turns communication with the screen on or off
 lt24_rs: tells the screen if we're sending a command or actual image data
 lt24_reset_n: resets the screen
 lt24_data: the actual data (colors, commands etc.) being sent to the screen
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
 (
    input clock,
    input global_reset,
    input [3:0] image_input,
    input [4:0] double_digit_value,
    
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
localparam MICROCONTROLLER_X_1 = 50;
localparam MICROCONTROLLER_Y_1 = 41; 

localparam PINS_X_1 = 23;
localparam PINS_X_2 = 190;
localparam PINS_Y_1 = 30;
localparam PIN_DIGIT_Y_OFFSET = 32;
localparam PINS_Y_2 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 1;
localparam PINS_Y_3 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 2;
localparam PINS_Y_4 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 3;
localparam PINS_Y_5 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 4;
localparam PINS_Y_6 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 5;
localparam PINS_Y_7 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 6;
localparam PINS_Y_8 = PINS_Y_1 + PIN_DIGIT_Y_OFFSET * 7;

localparam DIGITS_X_2_COLUMN_1 = 190;
localparam DIGITS_X_2_COLUMN_2 = 201;
localparam DIGITS_X_2_COLUMN_3 = 213;
localparam DIGITS_Y_1 = 35;
localparam DIGITS_Y_2 = DIGITS_Y_1 + PIN_DIGIT_Y_OFFSET * 1;
localparam DIGITS_Y_3 = DIGITS_Y_1 + PIN_DIGIT_Y_OFFSET * 2;
localparam DIGITS_Y_4 = DIGITS_Y_1 + PIN_DIGIT_Y_OFFSET * 3;
localparam DIGITS_Y_5 = DIGITS_Y_1 + PIN_DIGIT_Y_OFFSET * 4;
localparam DIGITS_Y_6 = DIGITS_Y_1 + PIN_DIGIT_Y_OFFSET * 5;
localparam DIGITS_Y_7 = DIGITS_Y_1 + PIN_DIGIT_Y_OFFSET * 6;
localparam DIGITS_Y_8 = DIGITS_Y_1 + PIN_DIGIT_Y_OFFSET * 7;

localparam BACKGROUND_X_2 = 179;
localparam BACKGROUND_Y_1 = 28;
localparam BACKGROUND_Y_OFFSET = 35;
localparam BACKGROUND_Y_2 = BACKGROUND_Y_1 + BACKGROUND_Y_OFFSET * 1;
localparam BACKGROUND_Y_3 = BACKGROUND_Y_1 + BACKGROUND_Y_OFFSET * 2;
localparam BACKGROUND_Y_4 = BACKGROUND_Y_1 + BACKGROUND_Y_OFFSET * 3;
localparam BACKGROUND_Y_5 = BACKGROUND_Y_1 + BACKGROUND_Y_OFFSET * 4;
localparam BACKGROUND_Y_6 = BACKGROUND_Y_1 + BACKGROUND_Y_OFFSET * 5;
localparam BACKGROUND_Y_7 = BACKGROUND_Y_1 + BACKGROUND_Y_OFFSET * 6;
localparam BACKGROUND_Y_8 = BACKGROUND_Y_1 + BACKGROUND_Y_OFFSET * 7;

// sprite names
localparam MICROCONTROLLER_SPRITE = 1;
localparam GPIO_ON_OFF_SPRITE = 2;
localparam POWER_3V_SPRITE = 3;
localparam POWER_5V_SPRITE = 4;
localparam GND_PIN_SPRITE = 5;
localparam DIGIT_SPRITE = 6;
localparam PWM_BACK_SPRITE = 7;
localparam DAC_BACK_SPRITE = 8;
localparam SYMBOL_PERCENT = 10;

localparam SPRITE_INSTANCE = 13; // update this based on the number of sprites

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

//TODO (KD): Increase this wire size based on if we use letters
wire [3:0] tens_digit = double_digit_value / 10;
wire [3:0] ones_digit = double_digit_value % 10;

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
    .WIDTH    (X_COUNTER_REGISTER_WIDTH),
    .MAX_VALUE(LCD_WIDTH-1)
) 
x_counter 
(
    .clock     (clock     ),
    .reset     (reset_app  ),
    .enable    (pixel_ready),
    .count_value(x_count    )
);

// begin y counter to be used in LT24SpriteDisplay
CounterNBit
#(
    .WIDTH    (Y_COUNTER_REGISTER_WIDTH),
    .MAX_VALUE(LCD_HEIGHT-1)
) 
y_counter 
(
    .clock     (clock     ),
    .reset     (reset_app  ),
    .enable    (y_count_enable),
    .count_value(y_count    )
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      MICROCONTROLLER_SPRITE),
    .X_BEGIN         (      MICROCONTROLLER_X_1),
    .Y_BEGIN         (      MICROCONTROLLER_Y_1)
) 
microcontroller_sprite
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(               ), // empty as the image does not change
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[0]),
    .pixel_data     (sprite_pixel[0]),
    .x_address  (x_count),
    .y_address  (y_count)
);

 
LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      POWER_3V_SPRITE),
    .X_BEGIN         (      PINS_X_1),
    .Y_BEGIN         (      PINS_Y_1)
) 
power_3v_sprite
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(               ),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[1]),
    .pixel_data(sprite_pixel[1]),
    .x_address  (x_count),
    .y_address  (y_count)

);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      POWER_5V_SPRITE),
    .X_BEGIN         (      PINS_X_1),
    .Y_BEGIN         (      PINS_Y_2)
) 
power_5v_sprite
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(                   ),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[2]),
    .pixel_data(sprite_pixel[2]),
    .x_address  (x_count),
    .y_address  (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      GND_PIN_SPRITE),
    .X_BEGIN         (      PINS_X_1),
    .Y_BEGIN         (      PINS_Y_3)
) 
gnd_pin_sprite_1
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(                   ),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[3]),
    .pixel_data(sprite_pixel[3]),
    .x_address  (x_count),
    .y_address  (y_count)

);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      GND_PIN_SPRITE),
    .X_BEGIN         (      PINS_X_1),
    .Y_BEGIN         (      PINS_Y_4)
) 
gnd_pin_sprite_2
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(                   ),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[4]),
    .pixel_data(sprite_pixel[4]),
    .x_address  (x_count),
    .y_address  (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      GPIO_ON_OFF_SPRITE),
    .X_BEGIN         (      PINS_X_1),
    .Y_BEGIN         (      PINS_Y_5)
) 
gpio_pin_sprite_1
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(image_input[0]),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[5]),
    .pixel_data(sprite_pixel[5]),
    .x_address  (x_count),
    .y_address  (y_count)

);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      GPIO_ON_OFF_SPRITE),
    .X_BEGIN         (      PINS_X_1),
    .Y_BEGIN         (      PINS_Y_6)
) 
gpio_pin_sprite_2
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(~image_input[0]), // the negation of gpio pin sprite 1
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[6]),
    .pixel_data(sprite_pixel[6]),
    .x_address  (x_count),
    .y_address  (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      GPIO_ON_OFF_SPRITE),
    .X_BEGIN         (      PINS_X_1),
    .Y_BEGIN         (      PINS_Y_7)
) 
gpio_pin_sprite_3
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(image_input[1]),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[7]),
    .pixel_data(sprite_pixel[7]),
    .x_address  (x_count),
    .y_address  (y_count)

);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      GPIO_ON_OFF_SPRITE),
    .X_BEGIN         (      PINS_X_1),
    .Y_BEGIN         (      PINS_Y_8)
) 
gpio_pin_sprite_4
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(~image_input[1]), // the negation of gpio pin sprite 3
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[8]),
    .pixel_data(sprite_pixel[8]),
    .x_address  (x_count),
    .y_address  (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      DIGIT_SPRITE),
    .X_BEGIN         (      DIGITS_X_2_COLUMN_1),
    .Y_BEGIN         (      DIGITS_Y_1)
) 
tens_digit_sprite_1
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(tens_digit),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[9]),
    .pixel_data(sprite_pixel[9]),
    .x_address  (x_count),
    .y_address  (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      DIGIT_SPRITE),
    .X_BEGIN         (      DIGITS_X_2_COLUMN_2),
    .Y_BEGIN         (      DIGITS_Y_1)
) 
ones_sprite_1
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(ones_digit),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[10]),
    .pixel_data(sprite_pixel[10]),
    .x_address  (x_count),
    .y_address  (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (      DIGIT_SPRITE),
    .X_BEGIN         (      DIGITS_X_2_COLUMN_3),
    .Y_BEGIN         (      DIGITS_Y_1)
) 
percentage_symbol
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(SYMBOL_PERCENT),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[11]),
    .pixel_data(sprite_pixel[11]),
    .x_address  (x_count),
    .y_address  (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_SELECTOR  (       PWM_BACK_SPRITE),
    .X_BEGIN         (      BACKGROUND_X_2),
    .Y_BEGIN         (      BACKGROUND_Y_1)
) 
pwm_back_sprite
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(               ),
    .pixel_ready    (pixel_ready),
    .pixel_write    (update_pixel[12]),
    .pixel_data(sprite_pixel[12]),
    .x_address  (x_count),
    .y_address  (y_count)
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
                    sprite_pixel[10]&
                    sprite_pixel[11]&
                    sprite_pixel[12];
endmodule