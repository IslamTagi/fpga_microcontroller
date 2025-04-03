# Coding Style for FPGA Software

## Revision History

| Author    | Date          | Changes                       |
| ---       | ---           | ---                           |
| Islam     | 03.04.2025    | Standardizing coding style    |

## Table of Contents

1. [Module File Example](#module-file-example)  


<!-- TODO (IT): Add style per type ie module name: PascalCase -->
<!-- TODO (IT): Add if-else blocks -->

## Module File Example

For a module called `ExampleModule` in a file `ExampleModule.v` the header to the verilog file should look like:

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

where the actual Module is structured as follows:

```verilog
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

// small description of why register is needed 
reg [PARAM_1-1:0] register_name [0:(1<<PARAM_TWO)-1]; // small description of internal register to side
integer i;

always @ (posedge clock)
begin
    if (1'b1 == reset)
    begin
        for(i=0; i< (1<<PARAM_TWO)-1; i=i+1)
        begin
            register_name[i] <= {PARAM_1{1'b0}};
        end
        read_data <= {PARAM_1{1'b0}};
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
