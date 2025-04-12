# ELEC5566M Mini-Project Repository

This is the blank repository in which you must incrementally commit your code.

For image_converter.bash:

Use it to convert PNG images to usable rgb565 files. 

Requirements:
- Images must already be resized to the desired resolution. This website can be used: https://imageresizer.com/

Steps: 
1. Add the appropriately sized image to the repository folder under lcd_image_files
2. Open UBUNTU terminal (can use WSL to access this) - We need ubuntu for the bash file
3. Enter the repositry directory (ELEC5566M-Mini-Project-Group-3) code may look something like this 
cd /mnt/c/Users/Abdelkarim/Workspace/ELEC5566M-Mini-Project-Group-3
4. Execute the following lines 
```bash
cd ./lcd_image_files
./image_converter.bash <image_name>.png
```
5. The output file will be created in the `lcd_image_files` folder and can be read by the fpga using the LT24SpriteDisplay.v module