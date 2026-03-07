#!/bin/sh
OUTPUT="context.txt"
> "$OUTPUT"

find . -type f \( -name "*.asm" -o -name "*.c" -o -name "*.h" -o -name "*.ld" -o -name "*.sh" -o -name "Makefile" \) | while read file
do
    echo "===== $file =====" >> "$OUTPUT"
    cat "$file" >> "$OUTPUT"
    echo -e "\n" >> "$OUTPUT"
done
echo "context.txt gerado."