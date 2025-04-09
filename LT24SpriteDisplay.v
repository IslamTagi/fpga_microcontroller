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
 IMAGE_WIDTH: width of image inputted by user
 IMAGE_HEIGHT: height of imnage inputted by user in top level
 X_BEGIN: beginning position of image in x
 Y_BEGIN: beginning position of image in y
 
 clock: functions on positive clock edge
 global_reset: resets the screen to default setting
 reset_app: resets user logic
 image_state: reads the input to determine what sprite image to display
 pixel_ready: 
 x_address: position in x
 y_address: position in y 
 pixel_write: gives the green light to write on a pixel
 pixel_data: holds the 16 bit rgb565 value of the pixel
 
 */

 
module LT24SpriteDisplay
#(
    parameter IMAGE_WIDTH = 100,
    parameter IMAGE_HEIGHT = 133,
    parameter X_BEGIN = 0,
    parameter Y_BEGIN = 0
)
(
    input               clock,
    input               global_reset,
    input               reset_app,
    input               image_state,
    input               pixel_ready,
    
    output reg          pixel_write,
    output reg  [15:0]  pixel_data,
    input  [ 7:0]  x_address,
    input [ 8:0]  y_address
);

// lcd display
localparam LCD_WIDTH    = 240;
localparam LCD_HEIGHT   = 320;
localparam WHITE        = 16'hFFFF;

// image location
localparam X_END   = X_BEGIN + IMAGE_WIDTH;
localparam Y_END   = Y_BEGIN + IMAGE_HEIGHT;

// local variables

reg [15:0] large_image[13299:0]; // Depth of 13300 as image is 100 x 133 pi
reg [15:0] large_image_2[13299:0];

// read rgb565 image file from lcd_image_files folder
initial
begin
    $readmemh("lcd_image_files/lcd_image_100_133.txt",large_image);
    $readmemh("lcd_image_files/lcd_image_100_133_greyscale.txt",large_image_2);
end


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
        pixel_data              <= 16'b0;
    end
  else if (1'b1 == pixel_ready)
  begin
        
        // image is displayed on lcd screen
        if ((x_address >= X_BEGIN && x_address < X_END) && (y_address >= Y_BEGIN && y_address < Y_END))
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