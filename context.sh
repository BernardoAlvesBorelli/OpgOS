#!/bin/bash
echo "--- PROJECT CONTEXT ---" > context.txt
# Adicionei o path ./kernel/include/ ao find
find . -type f \( -name "*.c" -o -name "*.h" -o -name "*.S" -o -name "*.ld" -o -name "Makefile" -o -name "*.config" -o -name "*.sh" \) -not -path "./isodir/*" | while read file; do
    echo "FILE: $file" >> context.txt
    cat "$file" >> context.txt
    echo -e "\n------------------------\n" >> context.txt
done