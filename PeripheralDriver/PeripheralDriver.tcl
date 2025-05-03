# Copyright (C) 2023  Intel Corporation. All rights reserved.
# Your use of Intel Corporation's design tools, logic functions 
# and other software and tools, and any partner logic 
# functions, and any output files from any of the foregoing 
# (including device programming or simulation files), and any 
# associated documentation or information are expressly subject 
# to the terms and conditions of the Intel Program License 
# Subscription Agreement, the Intel Quartus Prime License Agreement,
# the Intel FPGA IP License Agreement, or other applicable license
# agreement, including, without limitation, that your use is for
# the sole purpose of programming logic devices manufactured by
# Intel and sold by Intel or its authorized distributors.  Please
# refer to the applicable agreement for further details, at
# https://fpgasoftware.intel.com/eula.

# Quartus Prime Version 22.1std.2 Build 922 07/20/2023 SC Lite Edition
# File: C:\Users\islam\Workspace\ELEC5566M-Mini-Project-Group-3\PeripheralDriver\PeripheralDriver.tcl
# Generated on: Sat May  3 21:17:38 2025

package require ::quartus::project

set_location_assignment PIN_K14 -to clock
set_location_assignment PIN_AD19 -to lt24_data[15]
set_location_assignment PIN_AJ17 -to lt24_data[0]
set_location_assignment PIN_AJ19 -to lt24_data[1]
set_location_assignment PIN_AK19 -to lt24_data[2]
set_location_assignment PIN_AK18 -to lt24_data[3]
set_location_assignment PIN_AE16 -to lt24_data[4]
set_location_assignment PIN_AF16 -to lt24_data[5]
set_location_assignment PIN_AG17 -to lt24_data[6]
set_location_assignment PIN_AA18 -to lt24_data[7]
set_location_assignment PIN_AA19 -to lt24_data[8]
set_location_assignment PIN_AE17 -to lt24_data[9]
set_location_assignment PIN_AC20 -to lt24_data[10]
set_location_assignment PIN_AH19 -to lt24_data[11]
set_location_assignment PIN_AJ20 -to lt24_data[12]
set_location_assignment PIN_AH20 -to lt24_data[13]
set_location_assignment PIN_AK21 -to lt24_data[14]
set_location_assignment PIN_AD20 -to lt24_cs_n
set_location_assignment PIN_AJ21 -to lt24_lcd_on
set_location_assignment PIN_AH17 -to lt24_wr_n
set_location_assignment PIN_AG16 -to lt24_rs
set_location_assignment PIN_AG20 -to lt24_reset_n
set_location_assignment PIN_AH18 -to lt24_rd_n
set_location_assignment PIN_AE12 -to reset
set_location_assignment PIN_AA14 -to gpio_write[0]
set_location_assignment PIN_AA15 -to gpio_write[1]
set_location_assignment PIN_W15 -to gpio_write[2]
set_location_assignment PIN_Y16 -to gpio_write[3]
set_location_assignment PIN_AB12 -to write_data[0]
set_location_assignment PIN_AC12 -to write_data[1]
set_location_assignment PIN_AF9 -to write_data[2]
set_location_assignment PIN_AF10 -to write_data[3]
set_location_assignment PIN_AD11 -to write_data[4]
set_location_assignment PIN_AD12 -to write_data[5]
set_location_assignment PIN_AE11 -to write_data[6]
set_location_assignment PIN_AC9 -to write_data[7]
set_location_assignment PIN_AD10 -to write_enable
