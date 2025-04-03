# Coding Style for FPGA Software

## Revision History

| Author    | Date          | Changes                       |
| ---       | ---           | ---                           |
| Islam     | 03.04.2025    | Standardizing coding style    |

## Table of Contents

1. [Verilog Settings](#verilog-settings)  
2. [Variable Naming Conventions](#variable-naming-conventions)  
3. [Behavioural Formatting Conventions](#behavioural-formatting-conventions)  
4. [Test Bench Conventions](#test-bench-conventions)  
5. [File Header Templates](#file-header-templates)  
6. [Module File Example](#module-file-example)  

<!-- TODO (IT): Add Test bench example -->

## Verilog Settings

Tabs should be converted to spaces of size 4.
Steps:
- In Quartus if a file is open go to `Tools` >> `Options...` >> `Text Editor`
- Check the `Insert space on Tab` box with a `Tab Size (in spaces)` of **4**

## Variable Naming Conventions

| Variable Type | Convention    | Example           |
| ---           | ---           | ---               |
| Module Name   | PascalCase    | `ModuleName`      |
| Parameters    | CAPS_LOCK     | `MAX_LOAD`        |
| Inputs/Outputs| snake_case    | `example_input`   |
| Registers     | snake_case    | `memory_register` |

## Behavioural Formatting Conventions

Behavioural logic statements( `for` `if` `else` `case` `begin` `end`) should be on isolated lines. `if` statements should put the compared variable on the **right hand side** of equivalent statements, for example:

```verilog
if (1'b1 == compared_variable)
begin
    // if logic
end
else
begin
    // else logic
end

for (i=0; i<=4; i=i+1)
begin
    // for logic (notice spacing between statement_1; statement_2)
end
```

The same should be done for all brackets. Notice how they are on different lines

```verilog
module ExampleModule
#(
    // brackets on new line for parameters
)
(
    // brackets on new line for variables
);

// calling an external module with parameters
ExampleModule2
#(
 .PARAM     (PARAM),
)
ModuleName
(
 .variable      (variable),
);

// calling an external module
ExampleModule3 ExampleModule
(
 .variable      (variable),
);
```

## Test Bench Conventions

Testbenches should be named according to the modules, with the testbench itself being named with a `_tb` appended to the module name, and the module used being appended with a `_dut` tag, as can be seen

```verilog
// name of testbench module
module ExampleModule_tb;

// name of module
ExampleModule
#(
 .PARAM1     (PARAM_ONE),
 .PARAM2     (PARAM2)
)
ExampleModule_dut // name of device under test
(
 .clock         (clock),
 .reset         (reset),
 ...
);
```

Within the testbench, tests should be defined, and return a success/fail message upon completion, as seen:

```verilog
initial
begin

    $display("%d ns\tSimulation Started",$time);  
    $monitor("%d ns, clock: %b, reset: %b", $time, clock, reset, ...);
    
    // test init
    clock = 1'b1;
    reset = 1'b1;
    #10
    
    // TEST 1 - *description of test*
    io_1 = 1'b1;
    clock = 1'b1;
    #10;
    
    if(16'hFFFF == output_data)
    begin
        // If match expected value from test then print success
        $display("TEST 1:1 WRITE SUCCESS"); 
    end
    else
    begin
        $display("TEST 1:1 WRITE FAIL"); 
    end
    
end
```

## File Header Templates

The following outlines a template header that can be used. In this example, a module called `ExampleModule` in a file `ExampleModule.v` should look like:

```verilog
/*
 Example Module 
 ----------------------------
 By: Author Name
 Date: DD.MM.YYYY
 
 Description
 ------------
 *small description of what module does*
 
 Chip Parameters 
 ------------
 PARAM_1: *parameter description*
 PARAM_TWO: *parameter 2 description*
 
 clock: functions on positive clock edge
 reset: *description of reset*
 io_1: *description of input 1*
 example_bus: *description of bus --> no need to include bus size*
 example_output: *description of output 2*
 
*/
```

A complimentary Test Bench header template that can be used:

```verilog
/*
 ExampleModule Testbench
 ----------------------------
 By: Author Name
 Date: DD.MM.YYYY
 
 Description
 ------------
 Testbench for ExampleModule.
 Tests:
    *description of all tests*
    - adding values
    - subtracting values
    - resetting values
    - writing to address
*/
```

## Module File Example

An example of a complete module file should look something like:

```verilog
/*
 Example Module 
 ----------------------------
 By: Author Name
 Date: DD.MM.YYYY
 
 Description
 ------------
 *small description of what module does*
 
 Chip Parameters 
 ------------
 PARAM_1: *parameter description*
 PARAM_TWO: *parameter 2 description*
 
 clock: functions on positive clock edge
 reset: *description of reset*
 io_1: *description of input 1*
 example_bus: *description of bus --> no need to include bus size*
 example_output: *description of output 2*
 
*/

module ExampleModule
#(
   parameter   PARAM_1 = 8,
   parameter   PARAM_TWO = 3
)
(  
    // sequential parameters
    input                       clock,
    input                       reset,
    
    // grouped description
    input                       io_1,
    output                      example_output,
    output reg [PARAM_TWO-1:0]  example_bus
);

// small description of what group of registers are for 
reg [PARAM_1-1:0] register_name [0:(1<<PARAM_TWO)-1]; // small description of internal register
reg [PARAM_1-1:0] register_2 [0:(1<<PARAM_TWO)-1]; // small description of register 2
integer i;

always @ (posedge clock)
begin
    if (1'b1 == reset)
    begin
        for(i=0; i< (1<<PARAM_TWO)-1; i=i+1)
        begin
            register_name[i] <= {PARAM_1{1'b0}};
        end
        example_output <= {PARAM_1{1'b0}};
    end
    else
    begin
        if (1'b1 == io_1)
        begin
            register_name[address] = io_1;
        end
        example_output <= register_name[address];
    end
end

endmodule
```
