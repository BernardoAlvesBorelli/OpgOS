#include <tty.h>
#include <vga.h>
#include <io.h>
#include <string.h>

static size_t terminal_row;
static size_t terminal_column;
static uint8_t terminal_color;
static uint16_t* terminal_buffer;

// Nova função para mover o cursor de hardware
void tty_update_cursor(void) {
    uint16_t pos = terminal_row * VGA_WIDTH + terminal_column;
    outb(0x3D4, 0x0F);
    outb(0x3D5, (uint8_t) (pos & 0xFF));
    outb(0x3D4, 0x0E);
    outb(0x3D5, (uint8_t) ((pos >> 8) & 0xFF));
}

void tty_initialize(void) {
    terminal_row = 0;
    terminal_column = 0;
    terminal_color = vga_entry_color(VGA_COLOR_LIGHT_GREY, VGA_COLOR_BLACK);
    terminal_buffer = VGA_MEMORY;
    // Usando nosso novo memset! (cada char VGA tem 2 bytes)
    for (size_t i = 0; i < VGA_WIDTH * VGA_HEIGHT; i++) {
        terminal_buffer[i] = vga_entry(' ', terminal_color);
    }
    tty_update_cursor();
}

void tty_putchar(char c) {
    if (c == '\n') {
        terminal_column = 0;
        terminal_row++;
    } else {
        const size_t index = terminal_row * VGA_WIDTH + terminal_column;
        terminal_buffer[index] = vga_entry(c, terminal_color);
        terminal_column++;
    }

    if (terminal_column >= VGA_WIDTH) {
        terminal_column = 0;
        terminal_row++;
    }

    if (terminal_row >= VGA_HEIGHT) {
        // Por enquanto apenas reseta, futuro: scroll
        terminal_row = 0;
    }
    
    tty_update_cursor(); // Atualiza o cursor após cada caractere
}

void tty_writestring(const char* data) {
    tty_write(data, strlen(data)); // Usando nosso novo strlen!
}

void tty_write(const char* data, size_t size) {
    for (size_t i = 0; i < size; i++)
        tty_putchar(data[i]);
}