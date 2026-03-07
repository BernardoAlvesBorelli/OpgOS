// bootmain.c - Onde a lógica em C começa
#define VIDEO_MEMORY 0xB8000
#define GREEN_ON_BLACK 0x0A

void bootmain() {
    // Aponta para o início da memória de vídeo colorida
    unsigned short* video = (unsigned short*)VIDEO_MEMORY;

    // Imprime 'C' (0x43) com cor Verde Claro (0x0A)
    // O byte alto é a cor, o baixo é o caractere
    video[0] = (GREEN_ON_BLACK << 8) | 'C';

    // Mantém o sistema rodando
    while(1) {
        __asm__ volatile("hlt");
    }
}