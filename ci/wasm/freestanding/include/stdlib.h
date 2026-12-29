#pragma once
#include <stddef.h>
#define EXIT_FAILURE 1
#define EXIT_SUCCESS 0
void *malloc(size_t);
void *calloc(size_t, size_t);
void *realloc(void *, size_t);
void free(void *);
void *aligned_alloc(size_t, size_t);
_Noreturn void abort(void);
_Noreturn void exit(int);
int abs(int);
void qsort(void *, size_t, size_t, int (*)(const void *, const void *));
long strtol(const char *restrict, char **restrict, int);
char *getenv(const char *);
