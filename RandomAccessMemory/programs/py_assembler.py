import sys
import re

# Set the ROM size (number of lines to fill with 0000 if needed)
ROM_SIZE = 64  # Change this to match your ROM capacity

# Lookup tables
dest_table = {
    '':    '000',
    'M':   '001',
    'D':   '010',
    'MD':  '011',
    'A':   '100',
    'AM':  '101',
    'AD':  '110',
    'AMD': '111'
}

comp_table = {
    '0':   '0101010', '1':   '0111111', '-1':  '0111010',
    'D':   '0001100', 'A':   '0110000', 'M':   '1110000',
    '!D':  '0001101', '!A':  '0110001', '!M':  '1110001',
    '-D':  '0001111', '-A':  '0110011', '-M':  '1110011',
    'D+1': '0011111', 'A+1': '0110111', 'M+1': '1110111',
    'D-1': '0001110', 'A-1': '0110010', 'M-1': '1110010',
    'D+A': '0000010', 'D+M': '1000010', 'D-A': '0010011',
    'D-M': '1010011', 'A-D': '0000111', 'M-D': '1000111',
    'D&A': '0000000', 'D&M': '1000000', 'D|A': '0010101',
    'D|M': '1010101'
}

jump_table = {
    '':    '000', 'JGT': '001', 'JEQ': '010',
    'JGE': '011', 'JLT': '100', 'JNE': '101',
    'JLE': '110', 'JMP': '111'
}

peripheral_base = 0
general_base = 16
# Predefined symbols
predefined = {
    'GPIO_READ_REG': peripheral_base+0,
    
    'LED_WRITE_REG': peripheral_base+1,
    
    'DAC_WRITE_REG': peripheral_base+2,
    'ADC_READ_REG': peripheral_base+3,

    'TIMER_CONTROL_REG': peripheral_base+4, 'TIMER_DIVIDER_REG': peripheral_base+5, 
    'TIMER_IMPULSE_REG': peripheral_base+6, 'TIMER_LOAD_REG': peripheral_base+7,
    'TIMER_TIMER_REG': peripheral_base+8,

    'PWM_DUTY_CYCLE_REG': peripheral_base+9,
}

def parse(lines):
    lines = [re.sub(r'//.*', '', line).strip() for line in lines]
    return [line for line in lines if line]

def first_pass(lines):
    symbols = dict(predefined)
    rom_addr = 0
    clean = []
    for line in lines:
        if line.startswith('(') and line.endswith(')'):
            symbols[line[1:-1]] = rom_addr
        else:
            clean.append(line)
            rom_addr += 1
    return clean, symbols

def assemble(lines, symbols):
    output = []
    next_var = general_base
    for line in lines:
        if line.startswith('@'):
            symbol = line[1:]
            if symbol.isdigit():
                addr = int(symbol)
            else:
                if symbol not in symbols:
                    symbols[symbol] = next_var
                    next_var += 1
                addr = symbols[symbol]
            output.append(f"{addr:04x}")
        else:
            dest, comp, jump = '', '', ''
            if '=' in line:
                dest, line = line.split('=')
            if ';' in line:
                comp, jump = line.split(';')
            else:
                comp = line
            cbin = comp_table.get(comp.strip())
            dbin = dest_table.get(dest.strip(), '000')
            jbin = jump_table.get(jump.strip(), '000')
            if cbin is None:
                raise ValueError(f"Invalid comp: {comp}")
            binary = '111' + cbin + dbin + jbin
            hexcode = f"{int(binary, 2):04x}"
            output.append(hexcode)
    return output

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python hack_assembler.py file.asm")
        sys.exit(1)

    with open(sys.argv[1], 'r') as f:
        lines = f.readlines()

    parsed = parse(lines)
    cleaned, symbols = first_pass(parsed)
    output = assemble(cleaned, symbols)

    # Pad to ROM_SIZE with zeros if needed
    while len(output) < ROM_SIZE:
        output.append("0000")

    outfile = sys.argv[1].replace('.asm', '.txt')
    with open(outfile, 'w') as f:
        for code in output:
            f.write(code + '\n')

    print(f"Assembly complete. Output written to {outfile}")
