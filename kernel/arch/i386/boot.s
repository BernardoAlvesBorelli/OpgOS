# Configurações do Multiboot
.set ALIGN,    1<<0
.set MEMINFO,  1<<1
.set FLAGS,    ALIGN | MEMINFO
.set MAGIC,    0x1BADB002
.set CHECKSUM, -(MAGIC + FLAGS)

.section .multiboot
.align 4
.long MAGIC
.long FLAGS
.long CHECKSUM

# Reserva espaço para a stack (16KB)
.section .bss
.align 16
stack_bottom:
.skip 16384 # 16 KiB
stack_top:

.section .text
.global _start

_start:
	# Configura a stack
	mov $stack_top, %esp

	# Chama o kernel principal (kmain)
	# No GAS, não precisamos de 'extern kmain', o linker resolverá.
	push %ebx        # Opcional: GRUB passa ponteiro multiboot em EBX
	call kmain

	# Loop infinito caso o kernel retorne
	cli
1:	hlt
	jmp 1b

# Adicione uma linha vazia no final do arquivo para evitar o aviso
