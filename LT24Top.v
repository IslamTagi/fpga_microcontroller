/*
 * LT24 Test Pattern Top
 * ------------------------
 * By: Abdelkarim Deesi
 * For: University of Leeds
 * Date: 02.04.2025
 *
 * Change Log
 * ----------
 *  1.0 - Initial Design
 *  1.1 - Correct xAddr/yAddr pipe-lining to be in sync with pixelData.
 *
 * Short Description
 * -----------------
 * This module is designed to interface with the LT24 Display Module
 * from Terasic. It makes use of the LT24Display IP core to show a
 * simple test pattern on the display.
 *
 */

 
 

module LT24Top (
    // Global Clock/Reset
    // - Clock
    input              clock,
    // - Global Reset
    input              globalReset,
    // - Application Reset - for debug
    output             resetApp,
    
    // LT24 Interface
    output             LT24Wr_n,
    output             LT24Rd_n,
    output             LT24CS_n,
    output             LT24RS,
    output             LT24Reset_n,
    output [     15:0] LT24Data,
    output             LT24LCDOn
);

//
// Local Variables
//
reg  [ 7:0] xAddr;
reg  [ 8:0] yAddr;
reg  [ 7:0] xAddr_IM;
reg  [ 8:0] yAddr_IM;
reg  [15:0] pixelData;
wire        pixelReady;
reg         pixelWrite;

reg [15:0] ram[13299:0]; // Depth of 13300 as image is 100 x 133 pi
initial
begin
	$readmemh("lcd_test.txt",ram); // Reads RGB565 image file
end

//
// LCD Display
//
localparam LCD_WIDTH  = 240;
localparam LCD_HEIGHT = 320;
//
// Image location
localparam IM_WIDTH = 100;
localparam IM_HEIGHT = 133;
localparam X_BEGIN = (LCD_WIDTH - IM_WIDTH) / 2;
localparam X_END   = X_BEGIN + IM_WIDTH;
localparam Y_BEGIN = (LCD_HEIGHT - IM_HEIGHT) / 2;
localparam Y_END   = Y_BEGIN + IM_HEIGHT;
//

LT24Display #(
    .WIDTH       (LCD_WIDTH  ),
    .HEIGHT      (LCD_HEIGHT ),
    .CLOCK_FREQ  (50000000   )
) Display (
    //Clock and Reset In
    .clock       (clock      ),
    .globalReset (globalReset),
    //Reset for User Logic
    .resetApp    (resetApp   ),
    //Pixel Interface
    .xAddr       (xAddr      ),
    .yAddr       (yAddr      ),
    .pixelData   (pixelData  ),
    .pixelWrite  (pixelWrite ),
    .pixelReady  (pixelReady ),
    //Use pixel addressing mode
    .pixelRawMode(1'b0       ),
    //Unused Command Interface
    .cmdData     (8'b0       ),
    .cmdWrite    (1'b0       ),
    .cmdDone     (1'b0       ),
    .cmdReady    (           ),
    //Display Connections
    .LT24Wr_n    (LT24Wr_n   ),
    .LT24Rd_n    (LT24Rd_n   ),
    .LT24CS_n    (LT24CS_n   ),
    .LT24RS      (LT24RS     ),
    .LT24Reset_n (LT24Reset_n),
    .LT24Data    (LT24Data   ),
    .LT24LCDOn   (LT24LCDOn  )
);


//
// X Counter for LCD
//
wire [7:0] xCount;
CounterNBit #(
    .WIDTH    (          8),
    .MAX_VALUE(LCD_WIDTH-1)
) xCounter (
    .clock     (clock     ),
    .reset     (resetApp  ),
    .enable    (pixelReady),
    .count_value(xCount    )
);

//
// Y Counter for LCD
//
wire [8:0] yCount;
wire yCntEnable = pixelReady && (xCount == (LCD_WIDTH-1));
CounterNBit #(
    .WIDTH    (           9),
    .MAX_VALUE(LCD_HEIGHT-1)
) yCounter (
    .clock     (clock     ),
    .reset     (resetApp  ),
    .enable    (yCntEnable),
    .count_value(yCount    )
);

/*
// The commented out sections were created when I was testing because I figured I had to make new
x and y counters for once we enter the loop of where the image will be. I thought this
becuase I realized that the original x and y counters are counting the coordinates of the
LCD and couldn't be used to read each row of the lcd_test.txt file.
I realised later that I could subtract the original x and y counter values by the 
width and height of the image to get them to read from the start of the file
//
// X Counter for image
//
wire [7:0] xCount_image;
CounterNBit #(
    .WIDTH    (          8),
    .MAX_VALUE(IM_WIDTH-1)
) xCounter_IM (
    .clock     (clock     ),
    .reset     (resetApp  ),
    .enable    (pixelReady),
    .count_value(xCount_image    )
);

//
// Y Counter for image
//
wire [8:0] yCount_image;
wire yCntEnable_image = pixelReady && (xCount_image == (IM_WIDTH-1));
CounterNBit #(
    .WIDTH    (           9),
    .MAX_VALUE(IM_HEIGHT-1)
) yCounter_IM (
    .clock     (clock     ),
    .reset     (resetApp  ),
    .enable    (yCntEnable_image),
    .count_value(yCount_image    )
);
*/

//
// Pixel Write
//
always @ (posedge clock or posedge resetApp) begin
    if (resetApp) begin
        pixelWrite <= 1'b0;
    end else begin
        //In this example we always set write high, and use pixelReady to detect when
        //to update the data.
        pixelWrite <= 1'b1;
        //You could also control pixelWrite and pixelData in a State Machine.
    end
end

// 
// Display image on LCD screen
//
always @ (posedge clock or posedge resetApp) begin
    if (resetApp) begin
        pixelData           <= 16'b0;
        xAddr               <= 8'b0;
        yAddr               <= 9'b0;
//        xAddr_IM            <= 8'b0;
//        yAddr_IM            <= 9'b0;
    end else if (pixelReady) begin
        
        //X/Y address are counters, they help us know our position on the LCD
        xAddr               <= xCount;
        yAddr               <= yCount;
        
        //Image is displayed on LCD screen
        if ((xCount >= X_BEGIN && xCount < X_END) && (yCount >= Y_BEGIN && yCount < Y_END))
        begin
//            xAddr_IM        <= xCount;
//            yAddr_IM        <= yCount;
            pixelData <= ram[IM_WIDTH * (yAddr-Y_BEGIN) + (xAddr-X_BEGIN)];
        end
        else 
        begin
            pixelData <= 16'b1111000000001111;
        end
    end
end

endmodule





