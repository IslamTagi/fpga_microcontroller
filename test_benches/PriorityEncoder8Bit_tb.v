/*
 Priority Encoder 8-Bit Test Bench
 ---------------------------------------
 By: Ryan Jamal
 Date: 14.05.2025
 
 Description
 ------------
 Outputs the index of the most signifant active bit of the 
 ADC input in 3-bit binary format
 Tests:
    - Bit shifts the input iteratively and checks if the output
      correctly identifies the most signifant bit
*/

`timescale 1 ns/100 ps

module PriorityEncoder8Bit_tb;

//inputs
reg [7:0] encoder_input;

// outputs
wire [2:0]    encoder_binary_output;

PriorityEncoder8Bit priority_encoder_8bit_dut
(
    .encoder_input(encoder_input),
    .encoder_binary_output(encoder_binary_output)
);

initial
begin

    $display("%d ns\tSimulation Started",$time);  
    $monitor("%d ns, encoder_input: %b, encoder_binary_output: %b",
              $time, encoder_input, encoder_binary_output);
    
    // Test case 1: Input = 00000000
    encoder_input = 8'b00000000;
    #10;
    
    // Test case 2: Input = 00000001
    encoder_input = 8'b00000001;
    #10;
    
    // Test case 3: Input = 00000011
    encoder_input = 8'b00000011;
    #10;

    // Test case 4: Input = 00000111
    encoder_input = 8'b00000111;
    #10;

    // Test case 5: Input = 00001111
    encoder_input = 8'b00001111;
    #10;

    // Test case 6: Input = 00011111
    encoder_input = 8'b00011111;
    #10;

    // Test case 7: Input = 00111111
    encoder_input = 8'b00111111;
    #10;

    // Test case 8: Input = 01111111
    encoder_input = 8'b01111111;
    #10;

    // Test case 9: Input = 11111111
    encoder_input = 8'b11111111;
    #10;
end

endmodule