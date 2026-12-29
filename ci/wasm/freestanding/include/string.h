#pragma once
#include <stddef.h>
void *memcpy(void *restrict, const void *restrict, size_t);
void *memmove(void *, const void *, size_t);
void *memset(void *, int, size_t);
int memcmp(const void *, const void *, size_t);
size_t strlen(const char *);
char *strncpy(char *restrict, const char *restrict, size_t);
int strcmp(const char *, const char *);
void *memchr(const void *, int, size_t);
char *strcat(char *restrict, const char *restrict);
char *strcpy(char *restrict, const char *restrict);
int strncmp(const char *, const char *, size_t);
char *strrchr(const char *, int);
char *strstr(const char *, const char *);
