#include <string.h>
#include <stdlib.h>
#include <limits.h>
#include <errno.h>

int errno;
void *memchr(const void *memory, int value, size_t size) {
    const unsigned char *p = memory;
    for (size_t i = 0; i < size; ++i) if (p[i] == (unsigned char)value) return (void *)(p + i);
    return NULL;
}
char *strcpy(char *restrict target, const char *restrict source) {
    char *result = target;
    while ((*target++ = *source++)) {}
    return result;
}
char *strcat(char *restrict target, const char *restrict source) {
    strcpy(target + strlen(target), source);
    return target;
}
int strncmp(const char *a, const char *b, size_t count) {
    for (size_t i = 0; i < count; ++i) {
        if ((unsigned char)a[i] != (unsigned char)b[i]) return (unsigned char)a[i] - (unsigned char)b[i];
        if (!a[i]) break;
    }
    return 0;
}
char *strrchr(const char *text, int value) {
    const char *last = NULL;
    do { if ((unsigned char)*text == (unsigned char)value) last = text; } while (*text++);
    return (char *)last;
}
char *strstr(const char *text, const char *needle) {
    size_t length = strlen(needle);
    if (!length) return (char *)text;
    for (; *text; ++text) if (!strncmp(text, needle, length)) return (char *)text;
    return NULL;
}
static int digit(unsigned char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'z') return c - 'a' + 10;
    if (c >= 'A' && c <= 'Z') return c - 'A' + 10;
    return 99;
}
long strtol(const char *restrict text, char **restrict end, int base) {
    const char *original = text;
    if (end) *end = (char *)original;
    if (base && (base < 2 || base > 36)) { errno = EINVAL; return 0; }
    while (*text == ' ' || (*text >= '\t' && *text <= '\r')) ++text;
    int negative = *text == '-';
    if (*text == '+' || *text == '-') ++text;
    if ((!base || base == 16) && text[0] == '0' && (text[1] == 'x' || text[1] == 'X') && digit(text[2]) < 16) {
        base = 16; text += 2;
    }
    if (!base) base = *text == '0' ? 8 : 10;
    const char *digits = text;
    unsigned long result = 0;
    unsigned long limit = (unsigned long)LONG_MAX + (unsigned)negative;
    int overflow = 0;
    int d;
    while ((d = digit((unsigned char)*text)) < base) {
        if (result > (limit - (unsigned)d) / (unsigned)base) overflow = 1;
        else if (!overflow) result = result * (unsigned)base + (unsigned)d;
        ++text;
    }
    if (text == digits) return 0;
    if (end) *end = (char *)text;
    if (overflow) { errno = ERANGE; return negative ? LONG_MIN : LONG_MAX; }
    if (!negative) return (long)result;
    return result == (unsigned long)LONG_MAX + 1 ? LONG_MIN : -(long)result;
}
