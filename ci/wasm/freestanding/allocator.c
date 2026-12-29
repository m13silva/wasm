#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <errno.h>

// This family uses Walloc underneath, but owns its own size metadata so that
// realloc never guesses the size/layout of an arbitrary Walloc allocation.
struct header { size_t size; size_t padding; };
static size_t outstanding;
void *jai_c_malloc(size_t size) {
    if (size > SIZE_MAX - sizeof(struct header)) { errno = ENOMEM; return NULL; }
    struct header *h = malloc(sizeof(*h) + size);
    if (!h) { errno = ENOMEM; return NULL; }
    h->size = size;
    outstanding += size;
    return h + 1;
}
void jai_c_free(void *pointer) {
    if (!pointer) return;
    struct header *h = (struct header *)pointer - 1;
    outstanding -= h->size;
    free(h);
}
void *jai_c_calloc(size_t count, size_t size) {
    if (size && count > SIZE_MAX / size) { errno = ENOMEM; return NULL; }
    size_t total = count * size;
    void *result = jai_c_malloc(total);
    if (result) memset(result, 0, total);
    return result;
}
void *jai_c_realloc(void *pointer, size_t size) {
    if (!pointer) return jai_c_malloc(size);
    if (!size) { jai_c_free(pointer); return NULL; }
    struct header *h = (struct header *)pointer - 1;
    void *result = jai_c_malloc(size);
    if (!result) return NULL;
    memcpy(result, pointer, h->size < size ? h->size : size);
    jai_c_free(pointer);
    return result;
}
size_t jai_c_outstanding_bytes(void) { return outstanding; }
