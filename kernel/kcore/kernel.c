#include <stdint.h>
#include <stddef.h>
#include <tty.h>
#include <gdt.h>

void kmain(void) {
    // 1. Inicializa o Terminal primeiro para podermos ver mensagens
    tty_initialize();
    tty_writestring("OpgOS v0.0.1\n");

    // 2. Instala a GDT
    tty_writestring("Instalando GDT... ");
    gdt_install();
    tty_writestring("[OK]\n");

    tty_writestring("Kernel Core rodando estavel em i386.\n");
}