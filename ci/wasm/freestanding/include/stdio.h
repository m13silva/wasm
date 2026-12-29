#pragma once
#include <stddef.h>
#include <stdarg.h>
// Opaque streams belong to the host runtime. This header supplies declarations,
// NOT dummy implementations or a Linux/WASI/Emscripten FILE layout.
typedef struct jai_host_file FILE;
extern FILE *stdin, *stdout, *stderr;
#define SEEK_SET 0
#define SEEK_CUR 1
#define SEEK_END 2
#define EOF (-1)
int printf(const char *restrict, ...);
int fprintf(FILE *restrict, const char *restrict, ...);
int snprintf(char *restrict, size_t, const char *restrict, ...);
int vsnprintf(char *restrict, size_t, const char *restrict, va_list);
int fflush(FILE *);
FILE *fopen(const char *restrict, const char *restrict);
int fclose(FILE *);
size_t fread(void *restrict, size_t, size_t, FILE *restrict);
size_t fwrite(const void *restrict, size_t, size_t, FILE *restrict);
int fseek(FILE *, long, int);
long ftell(FILE *);
int ferror(FILE *);
int feof(FILE *);
void clearerr(FILE *);
int remove(const char *);
