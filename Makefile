# Makefile Raiz
SRCDIR=src
BUILDDIR=$(abspath build)
IMAGE=$(BUILDDIR)/opgos.img

export BUILDDIR

all: $(IMAGE)

$(IMAGE): build_bootloader
	# Cria imagem de 1.44MB
	dd if=/dev/zero of=$(IMAGE) bs=512 count=2880
	# Formata como FAT12
	mkfs.fat -F 12 -n "OPGOS" $(IMAGE)
	# Instala o setor de boot no setor 0
	dd if=$(BUILDDIR)/bootloader.bin of=$(IMAGE) conv=notrunc
	# Copia o binário do loader para dentro da partição FAT
	mcopy -i $(IMAGE) $(BUILDDIR)/loader.bin "::loader.bin"

build_bootloader:
	$(MAKE) -C $(SRCDIR)/bootloader

clean:
	rm -rf $(BUILDDIR)/*
	rm -f context.txt

run: all
	qemu-system-i386 -fda $(IMAGE)