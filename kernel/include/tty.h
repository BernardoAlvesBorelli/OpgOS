#ifndef KCORE_TTY_H
#define KCORE_TTY_H

#include <stddef.h>
#include <stdint.h>

void tty_initialize(void);
void tty_putchar(char c);
void tty_write(const char* data, size_t size);
void tty_writestring(const char* data);
void tty_setcolor(uint8_t color);

#endif