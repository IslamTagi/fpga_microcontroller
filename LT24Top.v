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
 
 */
 
 module LT24Top
 (
    input clock,
    input reset,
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
localparam X_1_BEGIN = (LCD_WIDTH - IMAGE_WIDTH) / 2; // Must be under 240 
localparam Y_1_BEGIN = (LCD_HEIGHT - IMAGE_HEIGHT) / 2; // Must be under 320

wire [15:0] sprite1_pixel;

wire        pixel_ready;
wire        pixel_write;
wire [15:0] pixel_data; // this will hold the 16 bit rgb565 value
wire [7:0]  x_address;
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
    .globalReset (reset),
    
    // reset for user logic
    .resetApp    (             ),
    
    // pixel interface
    .xAddr       (x_address      ),
    .yAddr       (y_address      ),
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
    .global_reset(reset),
    .image_state(image_1_input),
    .pixel_ready    (pixel_ready),
    
    .pixel_write    (pixel_write),
    .pixel_data(sprite1_pixel),
    .x_address  (x_address),
    .y_address  (y_address)
);

// assign pixel_data = (pixel_ready) ? sprite1_pixel : 16'hF60F;
assign pixel_data = sprite1_pixel;

endmodule