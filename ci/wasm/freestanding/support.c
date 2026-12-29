#include <stddef.h>
#include <stdint.h>

void *memcpy(void *restrict d, const void *restrict s, size_t n) {
    unsigned char *a = d; const unsigned char *b = s;
    for (size_t i = 0; i < n; ++i) a[i] = b[i];
    return d;
}
void *memmove(void *d, const void *s, size_t n) {
    unsigned char *a = d; const unsigned char *b = s;
    if ((uintptr_t)a < (uintptr_t)b) {
        for (size_t i = 0; i < n; ++i) a[i] = b[i];
    } else {
        while (n) { --n; a[n] = b[n]; }
    }
    return d;
}
void *memset(void *d, int c, size_t n) {
    unsigned char *a = d;
    for (size_t i = 0; i < n; ++i) a[i] = (unsigned char)c;
    return d;
}
int memcmp(const void *a, const void *b, size_t n) {
    const unsigned char *x = a, *y = b;
    for (size_t i = 0; i < n; ++i) if (x[i] != y[i]) return (int)x[i] - (int)y[i];
    return 0;
}
size_t strlen(const char *s) { size_t n = 0; while (s[n]) ++n; return n; }
char *strncpy(char *restrict d, const char *restrict s, size_t n) {
    size_t i = 0;
    for (; i < n && s[i]; ++i) d[i] = s[i];
    for (; i < n; ++i) d[i] = 0;
    return d;
}
int strcmp(const char *a, const char *b) {
    while (*a && *a == *b) { ++a; ++b; }
    return (int)(unsigned char)*a - (int)(unsigned char)*b;
}
static void swap(unsigned char *a, unsigned char *b, size_t width) {
    for (size_t i = 0; i < width; ++i) { unsigned char t = a[i]; a[i] = b[i]; b[i] = t; }
}
static void sift(unsigned char *a, size_t root, size_t end, size_t w,
                 int (*cmp)(const void *, const void *)) {
    while (root < end / 2) {
        size_t child = root * 2 + 1;
        if (child + 1 < end && cmp(a + child*w, a + (child+1)*w) < 0) ++child;
        if (cmp(a + root*w, a + child*w) >= 0) return;
        swap(a + root*w, a + child*w, w); root = child;
    }
}
void qsort(void *base, size_t count, size_t width, int (*cmp)(const void *, const void *)) {
    if (count < 2 || !width) return;
    unsigned char *a = base;
    for (size_t i = count / 2; i; ) sift(a, --i, count, width, cmp);
    for (size_t end = count; end > 1; ) {
        swap(a, a + (--end)*width, width); sift(a, 0, end, width, cmp);
    }
}
float sqrtf(float x) { return __builtin_sqrtf(x); }
double sqrt(double x) { return __builtin_sqrt(x); }
float fabsf(float x) { return __builtin_fabsf(x); }
double fabs(double x) { return __builtin_fabs(x); }
// Applications must install b2SetAllocator before making a world. Never silently
// pair an aligned allocation with Walloc's incompatible free contract.
void *aligned_alloc(size_t alignment, size_t size) {
    (void)alignment; (void)size; __builtin_trap();
}
