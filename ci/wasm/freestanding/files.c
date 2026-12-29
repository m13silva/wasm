#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <errno.h>

// Handles and data are provided explicitly by the JS host's asset filesystem.
// FILE has no dependency on a Windows, Linux, WASI or Emscripten layout.
struct jai_host_file { int handle; int error; int eof; };
static FILE standard_streams[3] = {{0, 0, 0}, {1, 0, 0}, {2, 0, 0}};
FILE *stdin = &standard_streams[0], *stdout = &standard_streams[1], *stderr = &standard_streams[2];
extern int jai_host_file_open(const char *path);
extern long jai_host_file_read(int handle, void *buffer, size_t count);
extern long jai_host_file_write(int handle, const void *buffer, size_t count);
extern int jai_host_file_seek(int handle, long offset, int origin);
extern long jai_host_file_tell(int handle);
extern int jai_host_file_close(int handle);

FILE *fopen(const char *restrict path, const char *restrict mode) {
    if (!path || !mode) { errno = EINVAL; return NULL; }
    // This filesystem is intentionally read-only. Reject, do not fake, writes.
    if (strcmp(mode, "r") && strcmp(mode, "rb")) { errno = EACCES; return NULL; }
    int handle = jai_host_file_open(path);
    if (handle < 0) { errno = ENOENT; return NULL; }
    FILE *file = malloc(sizeof(*file));
    if (!file) { jai_host_file_close(handle); errno = ENOMEM; return NULL; }
    *file = (FILE){handle, 0, 0};
    return file;
}
int fclose(FILE *file) {
    if (!file || file->handle < 3) { errno = EBADF; return EOF; }
    int result = jai_host_file_close(file->handle);
    free(file);
    if (result) { errno = EIO; return EOF; }
    return 0;
}
size_t fread(void *restrict buffer, size_t size, size_t count, FILE *restrict file) {
    if (!size || !count) return 0;
    if (count > SIZE_MAX / size) { file->error = 1; errno = ERANGE; return 0; }
    size_t total = size * count;
    long result = jai_host_file_read(file->handle, buffer, total);
    if (result < 0) { file->error = 1; errno = EIO; return 0; }
    if ((size_t)result < total) file->eof = 1;
    return (size_t)result / size;
}
size_t fwrite(const void *restrict buffer, size_t size, size_t count, FILE *restrict file) {
    if (!size || !count) return 0;
    if (count > SIZE_MAX / size) { file->error = 1; errno = ERANGE; return 0; }
    long result = jai_host_file_write(file->handle, buffer, size * count);
    if (result < 0) { file->error = 1; errno = EIO; return 0; }
    return (size_t)result / size;
}
int fseek(FILE *file, long offset, int origin) {
    int result = jai_host_file_seek(file->handle, offset, origin);
    if (result) { file->error = 1; errno = EINVAL; return -1; }
    file->eof = 0;
    return 0;
}
long ftell(FILE *file) {
    long result = jai_host_file_tell(file->handle);
    if (result < 0) { file->error = 1; errno = EIO; }
    return result;
}
int ferror(FILE *file) { return file->error; }
int feof(FILE *file) { return file->eof; }
void clearerr(FILE *file) { file->error = file->eof = 0; }
int fprintf(FILE *restrict file, const char *restrict format, ...) {
    va_list args, copy;
    va_start(args, format);
    va_copy(copy, args);
    int count = vsnprintf(NULL, 0, format, copy);
    va_end(copy);
    if (count < 0) { va_end(args); return -1; }
    char *buffer = malloc((size_t)count + 1);
    if (!buffer) { va_end(args); errno = ENOMEM; return -1; }
    vsnprintf(buffer, (size_t)count + 1, format, args);
    va_end(args);
    size_t written = fwrite(buffer, 1, (size_t)count, file);
    free(buffer);
    return written == (size_t)count ? count : -1;
}
