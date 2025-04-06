/*
 LT24 Sprite Display
 ------------------------
 By: Abdelkarim Deesi
 Date: 06.04.2025

 Description
 -----------------
 This module is designed to interface with the LT24 Display Module
 from Terasic. It makes use of the LT24Display IP core to show images/sprites
 where I position them on the display.
 
 Chip Parameters 
 ------------
 clock: functions on positive clock edge
 global_reset: resets the screen to default setting
 image_state: reads the input to determine what sprite image to display
 
 reset_app: reset for user logic
 lt24_wr_n: tells the screen to save new data
 lt24_rd_n: tells the screen to send back data
 lt24_cs_n: turns communication with the screen on or off
 lt24_rs: tells the screen if we're sending a command or actual image data
 lt24_reset_n: resets the screen
 lt24_data: the actual data (colors, commands etc.) being sent to the screen
 lt24_lcd_on: enable backlight
 
 */

 
module LT24SpriteDisplay
(
    input              clock,
    input              global_reset,
    input              image_state,
    
    output             reset_app,
    
    // lt24 interface
    output             lt24_wr_n,
    output             lt24_rd_n,
    output             lt24_cs_n,
    output             lt24_rs,
    output             lt24_reset_n,
    output [     15:0] lt24_data,
    output             lt24_lcd_on
);

// local variables
reg  [ 7:0] x_address;
reg  [ 8:0] y_address;
reg  [15:0] pixel_data;
wire        pixel_ready;
reg         pixel_write;

reg [15:0] large_image[13299:0]; // Depth of 13300 as image is 100 x 133 pi
reg [15:0] large_image_2[13299:0]; 
initial

// read rgb565 image file from lcd_image_files folder
begin
    $readmemh("lcd_image_files/lcd_image_100_133.txt",large_image);
    $readmemh("lcd_image_files/lcd_image_100_133_greyscale.txt",large_image_2);
end

// lcd display
localparam LCD_WIDTH    = 240;
localparam LCD_HEIGHT   = 320;
localparam WHITE        = 16'hFFFF;

// image location
localparam IMAGE_WIDTH = 100;
localparam IMAGE_HEIGHT = 133;
localparam X_BEGIN = (LCD_WIDTH - IMAGE_WIDTH) / 2;
localparam X_END   = X_BEGIN + IMAGE_WIDTH;
localparam Y_BEGIN = (LCD_HEIGHT - IMAGE_HEIGHT) / 2;
localparam Y_END   = Y_BEGIN + IMAGE_HEIGHT;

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
    .resetApp    (reset_app   ),
    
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
    .reset     (resetApp  ),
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

// pixel write
always @ (posedge clock or posedge reset_app) 
begin
    if (reset_app)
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
        pixel_data              <= 16'b0;
        x_address               <= 8'b0;
        y_address               <= 9'b0;
    end
    else 
    if (pixel_ready)
    begin
       
        // x/y address are counters, they help us know our position on the lcd
        x_address               <= x_count;
        y_address               <= y_count;
        
        // image is displayed on lcd screen
        if ((x_count >= X_BEGIN && x_count < X_END) && (y_count >= Y_BEGIN && y_count < Y_END))
        begin
            // if user input is low, display image 1, if high, display image 2
            if (image_state == 1'b0)
            begin
                pixel_data <= large_image[IMAGE_WIDTH * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
            else
            begin
                pixel_data <= large_image_2[IMAGE_WIDTH * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
        end
        else
        begin
            pixel_data <= WHITE; // background is white
        end
    end
end

endmodule