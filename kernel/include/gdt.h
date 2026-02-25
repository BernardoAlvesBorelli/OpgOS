#ifndef KERNEL_GDT_H
#define KERNEL_GDT_H

#include <stdint.h>

// Estrutura de uma entrada na GDT
struct gdt_entry {
    uint16_t limit_low;
    uint16_t base_low;
    uint8_t  base_middle;
    uint8_t  access;
    uint8_t  granularity;
    uint8_t  base_high;
} __attribute__((packed));

// Estrutura do ponteiro que passamos para a instrução LGDT
struct gdt_ptr {
    uint16_t limit;
    uint32_t base;
} __attribute__((packed));

// Função para inicializar a GDT
void gdt_install(void);

#endif