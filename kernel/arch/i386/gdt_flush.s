.section .text
.global gdt_flush

gdt_flush:
    mov 4(%esp), %eax   # Pega o ponteiro da GDT (argumento da função)
    lgdt (%eax)         # Carrega a GDT

    mov $0x10, %ax      # 0x10 é o offset do nosso segmento de dados (gdt[2])
    mov %ax, %ds
    mov %ax, %es
    mov %ax, %fs
    mov %ax, %gs
    mov %ax, %ss
    
    # Faz um far jump para recarregar o CS (Segmento de Código)
    # 0x08 é o offset do nosso segmento de código (gdt[1])
    ljmp $0x08, $.flush

.flush:
    ret