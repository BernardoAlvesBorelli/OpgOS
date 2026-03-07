bits 16
org 0x7C00

; --- Cabeçalho FAT12 (BPB) ---
jmp short start
nop
bdb_oem:                    db 'MSWIN4.1'
bdb_bytes_per_sector:       dw 512
bdb_sectors_per_cluster:    db 1
bdb_reserved_sectors:       dw 1
bdb_fat_count:              db 2
bdb_dir_entries_count:      dw 224
bdb_total_sectors:          dw 2880
bdb_media_descriptor_type:  db 0xF0
bdb_sectors_per_fat:        dw 9
bdb_sectors_per_track:      dw 18
bdb_heads:                  dw 2
bdb_hidden_sectors:         dd 0
bdb_large_sector_count:     dd 0

ebr_drive_number:           db 0
                            db 0
ebr_signature:              db 0x29
ebr_volume_id:              db 0x12, 0x34, 0x56, 0x78
ebr_volume_label:           db 'OPGOS      '
ebr_system_id:              db 'FAT12   '

start:
    ; Setup de registradores
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    mov [ebr_drive_number], dl ; Salva o drive passado pela BIOS

    ; Imprime mensagem de carregamento (para debug)
    mov si, msg_loading
    call print

    ; 1. Resetar o drive de disco (importante para hardware real/QEMU)
    mov ah, 0
    mov dl, [ebr_drive_number]
    int 0x13

    ; 2. Localizar Root Directory
    ; LBA = Reserved + (FATs * SectorsPerFat) = 1 + (2 * 9) = 19
    mov ax, [bdb_sectors_per_fat]
    mov bl, [bdb_fat_count]
    mul bl
    add ax, [bdb_reserved_sectors]
    push ax                             

    ; Tamanho do Root Dir em setores
    mov ax, [bdb_dir_entries_count]
    shl ax, 5                           ; ax * 32
    xor dx, dx
    div word [bdb_bytes_per_sector]     
    
    mov cl, al                          ; quantidade de setores
    pop ax                              ; LBA inicial
    mov di, 0x8000                      ; Destino temporário
    call disk_read

    ; 3. Buscar LOADER.BIN
    mov cx, [bdb_dir_entries_count]
    mov di, 0x8000
.search:
    push cx
    mov si, loader_filename
    mov cx, 11
    push di
    repe cmpsb
    pop di
    je .found
    pop cx
    add di, 32
    loop .search
    jmp loader_not_found

.found:
    ; 4. Ler cluster inicial
    mov ax, [di + 26]
    mov [loader_cluster], ax

    ; 5. Carregar FAT na memória (0x8000)
    mov ax, [bdb_reserved_sectors]
    mov cl, [bdb_sectors_per_fat]
    mov di, 0x8000
    call disk_read

    ; 6. Carregar o arquivo LOADER.BIN em 0x1000
    mov bx, 0x1000                      ; Offset de destino
    
.load_loop:
    mov ax, [loader_cluster]
    add ax, 31                          ; Converter Cluster -> LBA (Disquete 1.44)
    
    mov cl, 1
    mov di, bx
    call disk_read
    add bx, 512

    ; Achar próximo cluster na FAT
    mov ax, [loader_cluster]
    mov cx, 3
    mul cx
    shr ax, 1                           
    mov si, 0x8000
    add si, ax
    mov ax, [si]

    test word [loader_cluster], 1
    jnz .odd
.even:
    and ax, 0x0FFF
    jmp .check
.odd:
    shr ax, 4
.check:
    mov [loader_cluster], ax
    cmp ax, 0x0FF8
    jl .load_loop

    ; 7. Salto para o Loader
    mov dl, [ebr_drive_number]
    jmp 0x0000:0x1000

loader_not_found:
    mov si, msg_not_found
    call print
    jmp error_halt

error_halt:
    mov si, msg_err
    call print
    cli
    hlt

; --- Rotinas de Suporte ---

; AX = LBA, CL = Qtd Setores, ES:DI = Destino
disk_read:
    push ax
    push bx
    push cx
    push dx
    push di

    push cx                             ; Salva qtd setores
    ; LBA -> CHS
    xor dx, dx
    div word [bdb_sectors_per_track]    ; ax = LBA / 18, dx = LBA % 18
    inc dx                              ; dx = Setor (1-18)
    mov cl, dl                          ; cl = setor
    xor dx, dx
    div word [bdb_heads]                ; ax = Cilindro, dx = Cabeça
    
    mov ch, al                          ; ch = Cilindro
    mov dh, dl                          ; dh = Cabeça
    mov dl, [ebr_drive_number]
    
    pop ax                              ; recupera qtd setores para AL
    mov bx, di                          ; !!! IMPORTANTE: BIOS usa ES:BX, não ES:DI
    mov ah, 0x02
    int 0x13
    jc error_halt                       ; Se houver erro de disco, para tudo

    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

print:
    mov ah, 0x0e
.l: lodsb
    or al, al
    jz .d
    int 0x10
    jmp .l
.d: ret

loader_filename:    db 'LOADER  BIN'
loader_cluster:     dw 0
msg_loading:        db 'Buscando Loader...', 0x0D, 0x0A, 0
msg_not_found:      db 'LOADER.BIN nao encontrado!', 0
msg_err:            db 'Erro de Disco!', 0

times 510-($-$$) db 0
dw 0xAA55