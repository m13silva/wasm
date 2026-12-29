#include <ft2build.h>
#include FT_FREETYPE_H
#include FT_MODULE_H
#include FT_SYSTEM_H
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

extern size_t jai_c_outstanding_bytes(void);
extern void *jai_c_calloc(size_t, size_t);
extern void *jai_c_realloc(void *, size_t);
extern void jai_c_free(void *);

static int test_allocator(void) {
    unsigned char *data = jai_c_calloc(8, 1);
    if (!data) return 10;
    for (unsigned i = 0; i < 8; ++i) {
        if (data[i]) { jai_c_free(data); return 11; }
        data[i] = (unsigned char)(i + 1);
    }
    unsigned char *grown = jai_c_realloc(data, 32);
    if (!grown) { jai_c_free(data); return 12; }
    for (unsigned i = 0; i < 8; ++i) if (grown[i] != i + 1) { jai_c_free(grown); return 13; }
    if (jai_c_realloc(grown, SIZE_MAX)) { jai_c_free(grown); return 14; }
    // Failed realloc must leave the old block valid.
    for (unsigned i = 0; i < 8; ++i) if (grown[i] != i + 1) { jai_c_free(grown); return 15; }
    jai_c_free(grown);
    if (jai_c_calloc(SIZE_MAX, 2)) return 16;
    return jai_c_outstanding_bytes() ? 17 : 0;
}

// Use the normal file-loading API and default modules, not a mock font engine.
int jai_test_freetype(void) {
    int allocation_result = test_allocator();
    if (allocation_result) return allocation_result;
    FT_Library library = NULL;
    FT_Face face = NULL;
    int result = 0;
    if (jai_c_outstanding_bytes()) return 1;
    if (FT_Init_FreeType(&library)) return 2;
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
    FT_Done_FreeType(library);
    if (jai_c_outstanding_bytes()) return 9;
    return result;
}
