# src/bootloader/Makefile
ASM=nasm
CC=i686-elf-gcc
LD=i686-elf-ld

# Flags para o compilador C (i686 puro)
CFLAGS=-m32 -ffreestanding -fno-pie -nostdlib -fno-stack-protector -O0
LDFLAGS=-m elf_i386 -T linker.ld

# Usando o BUILDDIR exportado pelo Makefile principal
OBJS=$(BUILDDIR)/loader_asm.o $(BUILDDIR)/bootmain.o

all: $(BUILDDIR)/bootloader.bin $(BUILDDIR)/loader.bin

$(BUILDDIR)/bootloader.bin: boot.asm
	mkdir -p $(BUILDDIR)
	$(ASM) -f bin $< -o $@

$(BUILDDIR)/loader.bin: $(OBJS)
	$(LD) $(LDFLAGS) $(OBJS) -o $@

$(BUILDDIR)/loader_asm.o: loader.asm
	$(ASM) -f elf32 $< -o $@

$(BUILDDIR)/bootmain.o: bootmain.c
	$(CC) $(CFLAGS) -c $< -o $@