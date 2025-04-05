''' 
Written by: Abdelkarim Deesi
Date: 02.04.2025

This script was generated using ChatGPT to allow us to convert an RGB565 file that is generated
from a website (detailed in README.md) into a usable list.
Prodedure is as follows: 
    1. Update 'Input File Path' param with the location of the RGB565 file (typically ending in .c)
    2. Update 'Output File Path' param with the location of the new file and the name.
    3. Toggle 'newline' in the final line of code to TRUE if you want a line break in between
                hex values (recommended) or FALSE if you want a single space
Toggling TRUE for 'newline' is recommended because we can see the number of rows, if they
match our resolution (or depth), then we know we have done this step correctly
'''

params = {'Input File Path': r"C:\Users\Abdelkarim\Downloads\lcd_test.c",
          'Output File Path': r"C:\Users\Abdelkarim\Workspace\ELEC5566M-Unit3-el20ad\3-2-LT24TestProject\lcd_test.txt"
}


def clean_data(input_file, output_file, newline = False):
    start_marker = "const LV_ATTRIBUTE_MEM_ALIGN LV_ATTRIBUTE_LARGE_CONST"

    with open(input_file, 'r') as f:
        lines = f.readlines()

    collecting = False
    brace_level = 0
    collected_lines = []

    for line in lines:
        if not collecting and start_marker in line:
            collecting = True
            # Find first '{' and start collecting from there
            brace_start = line.find('{')
            if brace_start != -1:
                brace_level = 1
                collected_lines.append(line[brace_start:])
        elif collecting:
            brace_level += line.count('{')
            brace_level -= line.count('}')
            collected_lines.append(line)
            if brace_level == 0:
                break

    result = ''.join(collected_lines).strip()

    if result.startswith("{"):
        result = result[1:]
    if result.endswith("};"):
        result = result[:-2]
    elif result.endswith("}"):
        result = result[:-1]

    # Remove commas, 0x, \n and doublespace
    result = result.replace("0x", "").replace("\n", "").replace("   ", " ").replace(",", "").strip()

    # Combine every two elements
    parts = result.split()
    combined = [parts[i] + parts[i + 1] for i in range(0, len(parts) - 1, 2)]
    connector = "\n" if newline else " "

    result = connector.join(combined)

    with open(output_file, "w") as f:
        f.write(result)

# If 'newline' = TRUE =>  16-bit values will appear on separate rows (recommended)
# If 'newline' = FALSE => 16-bit values will appear in one continuous row separated by a space
clean_data(params['Input File Path'], params['Output File Path'], newline=True)



