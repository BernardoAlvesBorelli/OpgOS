bits 16

; Exporta o símbolo para o Linker Script
global loader_entry
extern bootmain

; Seletores da GDT
CODE_SEG equ gdt_code - gdt_start
DATA_SEG equ gdt_data - gdt_start

section .entry
loader_entry:
    ; Setup Inicial
    xor ax, ax
    mov ds, ax
    mov es, ax

    call set_video_mode

    call check_cpu
    test ax, ax
    jz cpu_error

    mov si, loader_msg
    call print_string

    ; Ativação do A20
    call check_a20
    cmp ax, 1
    je .a20_done
    call enable_a20_bios
    call check_a20
    cmp ax, 1
    je .a20_done
    call enable_a20_fast
    call check_a20
    cmp ax, 1
    je .a20_done
    mov si, msg_a20_fail
    jmp fatal_error

.a20_done:
    mov si, msg_a20_ok
    call print_string

    call get_memory_map

    mov si, msg_ready
    call print_string

    ; Transição para Modo Protegido
    cli
    lgdt [gdt_descriptor]

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp CODE_SEG:start_protected_mode

; -------------------------------------------------------------------------
bits 32
section .text
start_protected_mode:
    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    ; Stack segura em 0x90000
    mov esp, 0x90000
    mov ebp, esp

    ; CHAMA A FUNÇÃO C
    call bootmain

    ; Trava caso o C retorne
    hlt
    jmp $

; --- FUNÇÕES DE SUPORTE (16 bits) ---
bits 16
cpu_error:
    mov si, msg_cpu_fail
    jmp fatal_error

fatal_error:
    call print_string
    mov si, msg_reboot
    call print_string
    xor ax, ax
    int 0x16
    jmp 0xFFFF:0x0000

check_cpu:
    pushf
    pushf
    pop ax
    and ax, 0x0FFF
    push ax
    popf
    pushf
    pop ax
    and ax, 0xF000
    cmp ax, 0xF000
    je .old
    or ax, 0xF000
    push ax
    popf
    pushf
    pop ax
    and ax, 0xF000
    jz .old
    popf
    mov ax, 1
    ret
.old:
    popf
    xor ax, ax
    ret

get_memory_map:
    mov si, msg_mmap_start
    call print_string
    xor ebx, ebx
    mov di, 0x9000
    mov [0x8500], word 0
.loop:
    mov eax, 0xE820
    mov edx, 0x534D4150
    mov ecx, 24
    int 0x15
    jc .done
    inc word [0x8500]
    add di, 24
    test ebx, ebx
    jnz .loop
.done:
    mov si, msg_mmap_ok
    call print_string
    ret

check_a20:
    pushf
    push ds
    push es
    xor ax, ax
    mov es, ax
    mov di, 0x0500
    not ax
    mov ds, ax
    mov si, 0x0510
    mov al, [es:di]
    push ax
    mov al, [ds:si]
    push ax
    mov byte [es:di], 0x00
    mov byte [ds:si], 0xFF
    cmp byte [es:di], 0xFF
    pop ax
    mov [ds:si], al
    pop ax
    mov [es:di], al
    mov ax, 0
    je .res
    mov ax, 1
.res:
    pop es
    pop ds
    popf
    ret

enable_a20_bios:
    mov ax, 0x2401
    int 0x15
    ret

enable_a20_fast:
    in al, 0x92
    or al, 2
    and al, 0xFE
    out 0x92, al
    ret

set_video_mode:
    mov ax, 0x0003
    int 0x10
    ret

print_string:
    push ax
    push bx
    mov ah, 0x0e
.loop:
    lodsb
    or al, al
    jz .done
    int 0x10
    jmp .loop
.done:
    pop bx
    pop ax
    ret

align 4
gdt_start:
    dq 0 
gdt_code:
    dw 0xFFFF, 0x0000, 0x9A00, 0x00CF
gdt_data:
    dw 0xFFFF, 0x0000, 0x9200, 0x00CF
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

loader_msg:     db "Loader OpgOS v1.1 (Hybrid)", 0x0D, 0x0A, 0
msg_a20_ok:     db "A20 OK.", 0x0D, 0x0A, 0
msg_a20_fail:   db "A20 Erro!", 0x0D, 0x0A, 0
msg_cpu_fail:   db "CPU Erro!", 0x0D, 0x0A, 0
msg_mmap_start: db "RAM Map...", 0x0D, 0x0A, 0
msg_mmap_ok:    db "RAM OK.", 0x0D, 0x0A, 0
msg_ready:      db "Pulando para C...", 0x0D, 0x0A, 0
msg_reboot:     db "Reboot?", 0