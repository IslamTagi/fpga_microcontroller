/*
 LT24 Sprite Display
 ------------------------
 By: Abdelkarim Deesi
 Date: 06.04.2025

 Description
 -----------------
 This module is designed to interface with the LT24 Display Module
 from Terasic. It makes use of the LT24Display IP core to show images/sprites
 on the LCD screen.
 
 Chip Parameters 
 ------------
 IMAGE_SELECTOR: dictates what images would appear on the screen
    - MICROCONTROLLER_SPRITE
    - GPIO_ON_OFF_SPRITE
    - POWER_3V_SPRITE
    - POWER_5V_SPRITE
    - GND_PIN_SPRITE
    - DIGIT_SPRITE
    - PWM_BACK_SPRITE
    - DAC_BACK_SPRITE
    - ADC_BACK_SPRITE
    - TIMER_SPRITE
    - LED_ON_OFF_SPRITE
 X_BEGIN: sets beginning position of image in x
 Y_BEGIN: defined by top level and sets beginning position of image in y
 LCD_WIDTH: width of screen
 LCD_HEIGHT: height of screen
 RGB_WIDTH: width of rgb values array
 
 clock: functions on positive clock edge
 global_reset: resets the screen to default setting
 reset_app: resets user logic
 image_value: reads the input to determine what sprite image to display
 pixel_ready: decides when pixel is ready to be written
 x_address: position in x axis
 y_address: position in y axis
 pixel_write: writes to pixel
 pixel_data: holds the 16 bit rgb565 value of the pixel
 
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
    -1 // this one will trigger compiler error.

module LT24SpriteDisplay
#(
    parameter IMAGE_SELECTOR = 0,
    parameter X_BEGIN = 0,
    parameter Y_BEGIN = 0,
    parameter LCD_WIDTH = 240,
    parameter LCD_HEIGHT = 320,
    parameter RGB_WIDTH = 16
)
(
    input               clock,
    input               global_reset,
    input               reset_app,
    input [4:0]         image_value,
    input               pixel_ready,
    
    output reg          pixel_write,
    output reg  [15:0]  pixel_data,
    input  [ 7:0]  x_address,
    input [ 8:0]  y_address
);


// image end location
wire [`CLOG2(LCD_WIDTH)-1:0] x_end;
wire [`CLOG2(LCD_HEIGHT)-1:0] y_end;

// registors containing image data
reg [RGB_WIDTH-1:00] display_image;      
reg [`CLOG2(LCD_WIDTH)-1:0] image_width;
reg [`CLOG2(LCD_HEIGHT)-1:0] image_height;

// localparams containing image width and height
localparam MICROCONTROLLER_SPRITE_WIDTH = 93;
localparam MICROCONTROLLER_SPRITE_HEIGHT = 198;
localparam PIN_SPRITE_WIDTH = 28;
localparam PIN_SPRITE_HEIGHT = 28;
localparam DIGIT_WIDTH  = 12;
localparam DIGIT_HEIGHT = 18;
localparam DIGIT_COUNT  = 11;
localparam PWM_BACKGROUND_SPRITE_WIDTH = 52;
localparam DAC_ADC_BACKGROUND_SPRITE_WIDTH = 58; 
localparam PWM_DAC_ADC_BACKGROUND_SPRITE_HEIGHT = 26; // same value for PWM & DAC & ADC

localparam WHITE        = 16'hFFFF;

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
localparam TIMER_SPRITE = 10;
localparam LED_ON_OFF_SPRITE = 11;

// registors same size as corresponding image resolution
reg [RGB_WIDTH-1:0] microcontroller_sprite[(MICROCONTROLLER_SPRITE_WIDTH*MICROCONTROLLER_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] pin_off_sprite[(PIN_SPRITE_WIDTH*PIN_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] gpio_on_sprite[(PIN_SPRITE_WIDTH*PIN_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] power_3v_sprite[(PIN_SPRITE_WIDTH*PIN_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] power_5v_sprite[(PIN_SPRITE_WIDTH*PIN_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] gnd_pin_sprite[(PIN_SPRITE_WIDTH*PIN_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] digit_spritesheet[(DIGIT_WIDTH*DIGIT_HEIGHT*DIGIT_COUNT)-1:0];
reg [RGB_WIDTH-1:0] pwm_back_sprite[(PWM_BACKGROUND_SPRITE_WIDTH*PWM_DAC_ADC_BACKGROUND_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] dac_back_sprite[(DAC_ADC_BACKGROUND_SPRITE_WIDTH*PWM_DAC_ADC_BACKGROUND_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] adc_back_sprite[(DAC_ADC_BACKGROUND_SPRITE_WIDTH*PWM_DAC_ADC_BACKGROUND_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] timer_on_sprite[(PIN_SPRITE_WIDTH*PIN_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] led_off_sprite[(PIN_SPRITE_WIDTH*PIN_SPRITE_HEIGHT)-1:0];
reg [RGB_WIDTH-1:0] led_on_sprite[(PIN_SPRITE_WIDTH*PIN_SPRITE_HEIGHT)-1:0];

// read rgb565 image file from lcd_image_files folder
initial
begin
    $readmemh("lcd_image_files/microcontroller.txt",microcontroller_sprite);
    $readmemh("lcd_image_files/pin_off.txt",pin_off_sprite);
    $readmemh("lcd_image_files/gpio_on.txt",gpio_on_sprite);
    $readmemh("lcd_image_files/3v_power.txt",power_3v_sprite);
    $readmemh("lcd_image_files/5v_power.txt",power_5v_sprite);
    $readmemh("lcd_image_files/gnd_pin.txt",gnd_pin_sprite);
    $readmemh("lcd_image_files/digits_spritesheet.txt",digit_spritesheet);
    $readmemh("lcd_image_files/pwm_back.txt",pwm_back_sprite);
    $readmemh("lcd_image_files/dac_back.txt",dac_back_sprite);
    $readmemh("lcd_image_files/adc_back.txt",adc_back_sprite);
    $readmemh("lcd_image_files/timer_on.txt",timer_on_sprite);
    $readmemh("lcd_image_files/led_off.txt",led_off_sprite);
    $readmemh("lcd_image_files/led_on.txt",led_on_sprite);
end

assign x_end = X_BEGIN + image_width;
assign y_end = Y_BEGIN + image_height;

// pixel write
always @ (posedge clock or posedge reset_app) 
begin
    if (1'b1 == reset_app)
    begin
        pixel_write <= 1'b0;
    end
    else 
    begin
        pixel_write <= 1'b1;
    end
end
 
// display image on lcd screen
always @ (posedge clock or posedge reset_app)
begin
    if (reset_app)
    begin
        pixel_data              <= WHITE;
    end
    else if (1'b1 == pixel_ready)
    begin
        // decide what images will be displayed depending on value of image selector
        case (IMAGE_SELECTOR)
            MICROCONTROLLER_SPRITE:
            begin
                image_width = MICROCONTROLLER_SPRITE_WIDTH;
                image_height = MICROCONTROLLER_SPRITE_HEIGHT;
                display_image <= microcontroller_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
            
            GPIO_ON_OFF_SPRITE: 
            begin
                image_width = PIN_SPRITE_WIDTH;
                image_height = PIN_SPRITE_HEIGHT;
                if (image_value == 1'b0)
                begin
                    display_image <= pin_off_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
                end
                else
                begin
                    display_image <= gpio_on_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
                end
            end
            
            POWER_3V_SPRITE:
            begin
                image_width = PIN_SPRITE_WIDTH;
                image_height = PIN_SPRITE_HEIGHT;
                display_image <= power_3v_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
            
            POWER_5V_SPRITE:
            begin
                image_width = PIN_SPRITE_WIDTH;
                image_height = PIN_SPRITE_HEIGHT;
                display_image <= power_5v_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
            
            GND_PIN_SPRITE:
            begin
                image_width = PIN_SPRITE_WIDTH;
                image_height = PIN_SPRITE_HEIGHT;
                display_image <= gnd_pin_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
            
            DIGIT_SPRITE:
            begin
                image_width = DIGIT_WIDTH;
                image_height = DIGIT_HEIGHT;
                display_image <= digit_spritesheet[(image_value * DIGIT_WIDTH) +
                                            image_width * DIGIT_COUNT * (y_address-Y_BEGIN) +
                                            (x_address-X_BEGIN)];                 
            end
            
            PWM_BACK_SPRITE:
            begin
                image_width = PWM_BACKGROUND_SPRITE_WIDTH;
                image_height = PWM_DAC_ADC_BACKGROUND_SPRITE_HEIGHT;
                display_image <= pwm_back_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end

            DAC_BACK_SPRITE:
            begin
                image_width = DAC_ADC_BACKGROUND_SPRITE_WIDTH;
                image_height = PWM_DAC_ADC_BACKGROUND_SPRITE_HEIGHT;
                display_image <= dac_back_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
            
            ADC_BACK_SPRITE:
            begin
                image_width = DAC_ADC_BACKGROUND_SPRITE_WIDTH;
                image_height = PWM_DAC_ADC_BACKGROUND_SPRITE_HEIGHT;
                display_image <= adc_back_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
            
            TIMER_SPRITE:
            begin
                image_width = PIN_SPRITE_WIDTH;
                image_height = PIN_SPRITE_HEIGHT;
                if (image_value == 1'b0)
                begin
                    display_image <= pin_off_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
                end
                else
                begin
                    display_image <= timer_on_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
                end
            end
            
            LED_ON_OFF_SPRITE: 
            begin
                image_width = PIN_SPRITE_WIDTH;
                image_height = PIN_SPRITE_HEIGHT;
                if (image_value == 1'b0)
                begin
                    display_image <= led_off_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
                end
                else
                begin
                    display_image <= led_on_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
                end
            end
            
            default: // default is pin_off
            begin
                image_width = PIN_SPRITE_WIDTH;
                image_height = PIN_SPRITE_HEIGHT;
                display_image <= pin_off_sprite[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
        endcase
        // image is displayed on lcd screen if it fits within required position range
        if ((x_address > X_BEGIN && x_address <= x_end) && (y_address >= Y_BEGIN && y_address < y_end))
        begin
            // write the display image value to pixel data
            pixel_data <= display_image;
        end
        else
        begin
            pixel_data <= WHITE;
        end
    end
end

endmodule