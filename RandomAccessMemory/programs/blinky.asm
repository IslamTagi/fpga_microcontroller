@LED_WRITE_REG
M=1
@3
D=A
@DAC_WRITE_REG
M=D
// (LOOP)
// @DAC_WRITE_REG
// D=M+1
// @DAC_WRITE_REG
// M=D
// @64
// D=D-A
// @LOOP
// D;JLT
// @3
// D=A
// @DAC_WRITE_REG
// M=D
// (STALL)
// @STALL
// 0;JMP


