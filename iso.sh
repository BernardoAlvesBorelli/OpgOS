#!/bin/bash
mkdir -p isodir/boot/grub
cp kernel/opgos.kernel isodir/boot/opgos.kernel
cat > isodir/boot/grub/grub.cfg << EOF
menuentry "OpgOS" {
	multiboot /boot/opgos.kernel
}
EOF
grub-mkrescue -o opgos.iso isodir