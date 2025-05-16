/*
 ADC Peripheral Test Bench
 ---------------------------------------
 By: Ryan Jamal
 Date: 14.05.2025
 
 Description
 ------------
 Analog to digital converter interface
 Tests:
    - Bit shifts the input iteratively and checks if the output
      correctly identifies the most signifant bit
*/

`timescale 1 ns/100 ps

module ADCPeripheral_tb;

//inputs
reg [7:0] adc_input;

// outputs
wire [3:0] adc_binary_output;

ADCPeripheral adc_peripheral_dut
(
    .adc_input(adc_input),
    .adc_binary_output(adc_binary_output)
);

initial
begin

    $display("%d ns\tSimulation Started",$time);  
    $monitor("%d ns, adc_input: %b, adc_binary_output: %b",
              $time, adc_input, adc_binary_output);
    
    // Test case 1: Input = 00000000
    adc_input = 8'b00000000;
    #10;
    
    // Test case 2: Input = 00000001
    adc_input = 8'b00000001;
    #10;
    
    // Test case 3: Input = 00000011
    adc_input = 8'b00000011;
    #10;

    // Test case 4: Input = 00000111
    adc_input = 8'b00000111;
    #10;

    // Test case 5: Input = 00001111
    adc_input = 8'b00001111;
    #10;

    // Test case 6: Input = 00011111
    adc_input = 8'b00011111;
    #10;

    // Test case 7: Input = 00111111
    adc_input = 8'b00111111;
    #10;

    // Test case 8: Input = 01111111
    adc_input = 8'b01111111;
    #10;

    // Test case 9: Input = 11111111
    adc_input = 8'b11111111;
    #10;
end

endmodule