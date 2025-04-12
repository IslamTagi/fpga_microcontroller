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
    parameter IMAGE_SELECTOR = 0,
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

// image end location
reg [8:0] x_end;
reg [8:0] y_end;

// to be assigned to pixel_data during the case statement
reg [15:00] display_image;      
reg [15:00] display_image_pair;
reg [7:0] image_width = 100;    // 8 bits is enough becuase value will be under 256 (2^8)
reg [8:0] image_height = 133;   // 9 bits becuase value will be under 512 (2^9)

// local variables

reg [15:0] image_1[13299:0]; // depth of image is 100 x 133 pi
reg [15:0] image_2[13299:0]; // greyscale of above image
reg [15:0] image_3[3299:0];  // depth of image 50 x 66 pi
reg [15:0] image_4[3299:0];  // greyscale of above image

// read rgb565 image file from lcd_image_files folder
initial
begin
    $readmemh("lcd_image_files/lcd_image_100_133.txt",image_1);
    $readmemh("lcd_image_files/lcd_image_100_133_greyscale.txt",image_2);
    $readmemh("lcd_image_files/lcd_image_50_66.txt",image_3);
    $readmemh("lcd_image_files/lcd_image_50_66_greyscale.txt",image_4);
end

always @(*) begin
    x_end = X_BEGIN + image_width;
    y_end = Y_BEGIN + image_height;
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
        case (IMAGE_SELECTOR)
            1:
            begin
                image_width = 100;
                image_height = 133;
                display_image = image_1[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
                display_image_pair = image_2[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
            2: 
            begin
                image_width = 50;
                image_height = 66;
                display_image = image_3[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
                display_image_pair = image_4[image_width * (y_address-Y_BEGIN) + (x_address-X_BEGIN)];
            end
            default: display_image = 1; // defualt displays image_1
        endcase
        // image is displayed on lcd screen
        if ((x_address >= X_BEGIN && x_address < x_end) && (y_address >= Y_BEGIN && y_address < y_end))
        begin
            // depending on image state input, display image 1 or image 2
            if (image_state == 1'b0)
            begin
                pixel_data <= display_image;
            end
            else
            begin
                pixel_data <= display_image_pair;
            end
        end
        else
        begin
            pixel_data <= WHITE; // background is white
        end
    end
end

endmodule