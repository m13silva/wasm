#include <stdlib.h>
#include <stdint.h>
#include <errno.h>

extern long jai_host_getenv(const char *name, char *buffer, size_t capacity);
char *getenv(const char *name) {
    static char *value;
    static size_t capacity;
    long count = jai_host_getenv(name, NULL, 0);
    if (count < 0) return NULL;
    size_t needed = (size_t)count + 1;
    if (needed > capacity) {
        char *replacement = malloc(needed);
        if (!replacement) { errno = ENOMEM; return NULL; }
        free(value);
        value = replacement;
        capacity = needed;
    }
    if (jai_host_getenv(name, value, capacity) != count) return NULL;
    return value;
}
