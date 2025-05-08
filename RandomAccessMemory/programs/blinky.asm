@3
D=A
@DAC_WRITE_REG
M=D // dac = 3
// (LOOP)
// @DAC_READ_REG
// D=M
// @3
// D=D+A
// @DAC_WRITE_REG
// M=D // increment by 1
// @26
// D=D-A
// @LOOP
// D;JLE


// (LOOP)
// @DAC_WRITE_REG
// M=M+1
// @26
// D=A
// @DAC_READ_REG
// D=D-M
// @LOOP
// D;JGT
