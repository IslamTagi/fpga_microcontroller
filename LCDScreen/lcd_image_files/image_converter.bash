#!/bin/bash

# Check for input
if [ -z "$1" ]; then
    echo "Usage: $0 <image.png>"
    exit 1
fi

input="$1"
basename=$(basename "$input" .png)
output="${basename}.txt"

# Convert image to raw RGB (8 bits per channel)
convert "$input" -depth 8 rgb:- | \
xxd -p -c 3 | \
awk '{
    hex=$1
    r = strtonum("0x" substr(hex,1,2))
    g = strtonum("0x" substr(hex,3,2))
    b = strtonum("0x" substr(hex,5,2))

    r5 = int(r / 8)
    g6 = int(g / 4)
    b5 = int(b / 8)

    rgb565 = (r5 * 2048) + (g6 * 32) + b5

    printf("%04x\n", rgb565)
}' > "$output"


echo "Done. Output written to $output"
