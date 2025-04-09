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
 image_1_input: input state for image, currently a button, later will be receiving commands from various parts of hte microcontroller
 
 lt24_wr_n: tells the screen to save new data
 lt24_rd_n: tells the screen to send back data
 lt24_cs_n: turns communication with the screen on or off
 lt24_rs: tells the screen if we're sending a command or actual image data
 lt24_reset_n: resets the screen
 lt24_data: the actual data (colors, commands etc.) being sent to the screen
 lt24_lcd_on: enable backlight
 
 */
 
 module LT24Top
 (
    input clock,
    input global_reset,
    input image_1_input,
    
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

 // Image properties
localparam IMAGE_WIDTH = 100;
localparam IMAGE_HEIGHT = 133;
//localparam X_1_BEGIN = 0; // Must be under 240 
//localparam X_2_BEGIN = 110; // Must be under 240 
//localparam Y_1_BEGIN = 0; // Must be under 240 
//localparam Y_2_BEGIN = 150; // Must be under 320

//wire [15:0] sprite_1_pixel;
//wire [15:0] sprite_2_pixel;
//wire [15:0] sprite_pixel [1:0];

wire        reset_app;
wire        pixel_ready;
//wire        pixel_1_write;
//wire        pixel_2_write;
wire        pixel_write;
wire [15:0] pixel_data; // this will hold the 16 bit rgb565 value
wire [7:0]  x_address;
wire [7:0]  x_2_address;
wire [8:0]  y_2_address;
wire [8:0]  y_address;

// instantiate display module
LT24Display
#(
    .WIDTH       (LCD_WIDTH  ),
    .HEIGHT      (LCD_HEIGHT ),
    .CLOCK_FREQ  (50000000   )
) 
Display 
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
    .pixelWrite  (pixel_write ),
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


// x counter for lcd
wire [7:0] x_count;

CounterNBit
#(
    .WIDTH    (          8),
    .MAX_VALUE(LCD_WIDTH-1)
) 
xCounter 
(
    .clock     (clock     ),
    .reset     (reset_app  ),
    .enable    (pixel_ready),
    .count_value(x_count    )
);

// y counter for lcd
wire [8:0] y_count;
wire y_count_enable = pixel_ready && (x_count == (LCD_WIDTH-1));

CounterNBit
#(
    .WIDTH    (           9),
    .MAX_VALUE(LCD_HEIGHT-1)
) 
yCounter 
(
    .clock     (clock     ),
    .reset     (reset_app  ),
    .enable    (y_count_enable),
    .count_value(y_count    )
);

/*

LT24SpriteDisplay
#(
    .IMAGE_WIDTH  (       IMAGE_WIDTH),
    .IMAGE_HEIGHT (      IMAGE_HEIGHT),
    .X_BEGIN         (      X_1_BEGIN),
    .Y_BEGIN         (      Y_1_BEGIN)
) 
sprite_1
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(image_1_input),
    .pixel_ready    (pixel_ready),
    .pixel_write    (pixel_1_write),
    .pixel_data     (sprite_1_pixel),
    .x_address  (x_count),
    .y_address  (y_count)
);

LT24SpriteDisplay
#(
    .IMAGE_WIDTH  (       IMAGE_WIDTH),
    .IMAGE_HEIGHT (      IMAGE_HEIGHT),
    .X_BEGIN         (      X_2_BEGIN),
    .Y_BEGIN         (      Y_2_BEGIN)
) 
sprite_2
(
    .clock(clock),
    .global_reset(global_reset),
    .reset_app (reset_app),
    .image_state(~image_1_input),
    .pixel_ready    (pixel_ready),
    .pixel_write    (pixel_2_write),
    .pixel_data(sprite_2_pixel),
    .x_address  (x_count),
    .y_address  (y_count)
);
*/
localparam N = 2;

reg [7:0] x_begin [1:0];
reg [7:0] y_begin [1:0];
wire [15:0] sprite_pixel [1:0];
wire [15:0] pixel_image_write [1:0];


initial 
begin
    x_begin[0] = 0;
    x_begin[1] = 110;
    
    y_begin[0] = 0;
    y_begin[1] = 150;
end

generate
    genvar i;
    for (i = 0; i < N; i = i + 1)
    begin : identical_sprite_display
        LT24SpriteDisplay
        #(
            .IMAGE_WIDTH  (       IMAGE_WIDTH),
            .IMAGE_HEIGHT (      IMAGE_HEIGHT),
            .X_BEGIN         (      x_begin[i]),
            .Y_BEGIN         (      y_begin[i])
        ) 
        sprite_2
        (
            .clock(clock),
            .global_reset(global_reset),
            .reset_app (reset_app),
            .image_state(~image_1_input),
            .pixel_ready    (pixel_ready),
            .pixel_write    (pixel_image_write[i]),
            .pixel_data(sprite_pixel[i]),
            .x_address  (x_count),
            .y_address  (y_count)
        ); 
    end
endgenerate

assign pixel_write = pixel_image_write[0] & pixel_image_write[1];
assign pixel_data = sprite_pixel[0] & sprite_pixel[1];

endmodule