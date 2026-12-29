#include <stdarg.h>
#include <stddef.h>
#include "printf.h"
#undef printf
#undef snprintf
#undef vsnprintf

extern void jai_host_putchar(int character);
void _putchar(char character) { jai_host_putchar((unsigned char)character); }
int printf(const char *format, ...) {
    va_list args; va_start(args, format);
    int result = vprintf_(format, args);
    va_end(args); return result;
}
int snprintf(char *buffer, size_t count, const char *format, ...) {
    va_list args; va_start(args, format);
    int result = vsnprintf_(buffer, count, format, args);
    va_end(args); return result;
}
int vsnprintf(char *buffer, size_t count, const char *format, va_list args) {
    return vsnprintf_(buffer, count, format, args);
}
