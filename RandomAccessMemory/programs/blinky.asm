@5000
D=A
@TIMER_DIVIDER_REG
M=D
@10000
D=A
@TIMER_IMPULSE_REG
M=D
@11 // source = divider, mode = impulse out, auto_reload = on, enable = on
D=A
@TIMER_CONTROL_REG
M=D
@LED_WRITE_REG
M=1