
# Require quartus project
package require ::quartus::project

# Set pin locations for LCD on GPIO 0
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
set_location_assignment PIN_AD19 -to lt24_data[15]
set_location_assignment PIN_AG20 -to lt24_reset_n
set_location_assignment PIN_AG16 -to lt24_rs
set_location_assignment PIN_AD20 -to lt24_cs_n
set_location_assignment PIN_AH18 -to lt24_rd_n
set_location_assignment PIN_AH17 -to lt24_wr_n
set_location_assignment PIN_AJ21 -to lt24_lcd_on

# Set pin location for clock
set_location_assignment PIN_AA16 -to clock

# Set pin location for global_reset
set_location_assignment PIN_AE12 -to global_reset

# Set pin location for gpio_input
set_location_assignment PIN_AD12    -to gpio_input[0]
set_location_assignment PIN_Y16     -to gpio_input[1]
set_location_assignment PIN_W15     -to gpio_input[2]
set_location_assignment PIN_AA15    -to gpio_input[3]
set_location_assignment PIN_AA14    -to gpio_input[4]
set_location_assignment PIN_AE11    -to gpio_input[5]
set_location_assignment PIN_AC9     -to gpio_input[6]

# set pin location for dac_percentage 
set_location_assignment PIN_AB12    -to dac_percentage[0]
set_location_assignment PIN_AC12    -to dac_percentage[1]
set_location_assignment PIN_AF9     -to dac_percentage[2]
set_location_assignment PIN_AF10    -to dac_percentage[3]
set_location_assignment PIN_AD11    -to dac_percentage[4]

# Commit assignments
export_assignments
