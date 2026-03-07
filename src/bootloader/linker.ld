OUTPUT_FORMAT("binary")
ENTRY(loader_entry)

SECTIONS
{
    /* O loader é carregado em 0x1000 pelo boot.asm */
    . = 0x1000;

    .text : {
        /* Garante que o código de entrada do ASM esteja no topo do arquivo */
        *(.entry)
        *(.text)
    }

    .data : {
        *(.data)
        *(.rodata)
    }

    .bss : {
        *(.bss)
    }
}