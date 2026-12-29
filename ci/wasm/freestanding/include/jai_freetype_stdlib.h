#pragma once
#include <freetype/config/ftstdlib.h>

// FreeType's documented standard-library override keeps its allocator family
// paired while Walloc itself retains its original malloc/free ABI.
void *jai_c_malloc(size_t);
void *jai_c_calloc(size_t, size_t);
void *jai_c_realloc(void *, size_t);
void jai_c_free(void *);
#undef ft_smalloc
#undef ft_scalloc
#undef ft_srealloc
#undef ft_sfree
#define ft_smalloc jai_c_malloc
#define ft_scalloc jai_c_calloc
#define ft_srealloc jai_c_realloc
#define ft_sfree jai_c_free
