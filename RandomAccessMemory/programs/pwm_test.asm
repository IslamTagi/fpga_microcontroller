@31
D=A
@TIMER_IMPULSE_REG
M=D
@3 // source = clock in, mode = impulse out, auto_reload = on, enable = on
D=A
@TIMER_CONTROL_REG
M=D
@3277 // duty cycle
D=A
@PWM_DUTY_CYCLE_REG
M=D
@LED_WRITE_REG
M=1