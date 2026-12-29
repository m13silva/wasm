#include <ft2build.h>
#include FT_FREETYPE_H
#include FT_MODULE_H
#include FT_SYSTEM_H
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

struct allocation { size_t size; size_t alignment_padding; };
static size_t outstanding;
static void *allocate(FT_Memory memory, long size) {
    (void)memory;
    if (size <= 0 || (unsigned long)size > SIZE_MAX - sizeof(struct allocation)) return NULL;
    struct allocation *header = malloc(sizeof(*header) + (size_t)size);
    if (!header) return NULL;
    header->size = (size_t)size;
    outstanding += header->size;
    return header + 1;
}
static void release(FT_Memory memory, void *block) {
    (void)memory;
    if (!block) return;
    struct allocation *header = (struct allocation *)block - 1;
    outstanding -= header->size;
    free(header);
}
static void *resize(FT_Memory memory, long old_size, long new_size, void *block) {
    if (new_size <= 0) { release(memory, block); return NULL; }
    void *result = allocate(memory, new_size);
    if (!result) return NULL;
    if (block) memcpy(result, block, (size_t)(old_size < new_size ? old_size : new_size));
    release(memory, block);
    return result;
}

// Use the normal file-loading API and default modules, not a mock font engine.
int jai_test_freetype(void) {
    struct FT_MemoryRec_ memory = {NULL, allocate, release, resize};
    FT_Library library = NULL;
    FT_Face face = NULL;
    int result = 0;
    if (outstanding) return 1;
    if (FT_New_Library(&memory, &library)) return 2;
    FT_Add_Default_Modules(library);
    if (FT_New_Face(library, "/assets/LatoLatin-Regular.ttf", 0, &face)) { result = 3; goto done; }
    if (FT_Set_Pixel_Sizes(face, 0, 24)) { result = 4; goto done; }
    if (!FT_Get_Char_Index(face, 'A')) { result = 5; goto done; }
    if (FT_Load_Char(face, 'A', FT_LOAD_RENDER)) { result = 6; goto done; }
    FT_Bitmap *bitmap = &face->glyph->bitmap;
    if (!bitmap->width || !bitmap->rows || !bitmap->buffer || bitmap->pixel_mode != FT_PIXEL_MODE_GRAY) {
        result = 7; goto done;
    }
    unsigned sum = 0;
    for (unsigned y = 0; y < bitmap->rows; ++y)
        for (unsigned x = 0; x < bitmap->width; ++x) sum += bitmap->buffer[y * bitmap->pitch + x];
    if (!sum || face->glyph->advance.x <= 0) result = 8;
done:
    if (face) FT_Done_Face(face);
    FT_Done_Library(library);
    if (outstanding) return 9;
    return result;
}
