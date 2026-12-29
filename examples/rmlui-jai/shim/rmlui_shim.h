// rmlui_shim.h - puente C estable para RmlUi.
//
// RmlUi es C++ y su RenderInterface es una clase virtual: Jai no puede
// construirla directamente. Este puente implementa esa interfaz en C++ y
// publica una lista de dibujo plana que Jai consume con la API abstracta del
// motor. El binding de Jai se genera con generate.jai a partir de este header.
#ifndef RMLUI_SHIM_H
#define RMLUI_SHIM_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct Rml_Context Rml_Context;

typedef struct Rml_Vertex {
    float x, y;
    float u, v;
    float r, g, b, a; // RGBA normalizado, premultiplicado
} Rml_Vertex;

typedef struct Rml_Draw_Command {
    int first_vertex;
    int vertex_count;
    uint32_t texture;
    int scissor_enabled;
    int scissor_x, scissor_y, scissor_w, scissor_h;
} Rml_Draw_Command;

typedef struct Rml_Texture {
    uint32_t id;
    int width, height;
    const unsigned char *pixels; // RGBA8 premultiplicado
} Rml_Texture;

int  rmlui_init(void);
void rmlui_shutdown(void);
const char *rmlui_version(void);

Rml_Context *rmlui_context_create(const char *name, int width, int height);
void rmlui_context_destroy(Rml_Context *ctx);
void rmlui_context_set_dimensions(Rml_Context *ctx, int width, int height);
int  rmlui_context_load_document(Rml_Context *ctx, const char *path);
void rmlui_context_update(Rml_Context *ctx);
void rmlui_context_render(Rml_Context *ctx);

void rmlui_context_mouse_move(Rml_Context *ctx, int x, int y, int mods);
void rmlui_context_mouse_down(Rml_Context *ctx, int button, int mods);
void rmlui_context_mouse_up(Rml_Context *ctx, int button, int mods);
void rmlui_context_mouse_wheel(Rml_Context *ctx, float delta, int mods);
void rmlui_context_key_down(Rml_Context *ctx, int key, int mods);
void rmlui_context_key_up(Rml_Context *ctx, int key, int mods);
void rmlui_context_text(Rml_Context *ctx, const char *utf8);

int rmlui_load_font(const char *path);

void rmlui_set_element_text(Rml_Context *ctx, const char *id, const char *text);
void rmlui_set_element_class(Rml_Context *ctx, const char *id, const char *class_name, int enable);

// Lista de dibujo del ultimo render. Valida hasta rmlui_frame_clear().
int rmlui_frame_vertex_count(void);
const Rml_Vertex *rmlui_frame_vertices(void);
int rmlui_frame_command_count(void);
const Rml_Draw_Command *rmlui_frame_command(int index);
int rmlui_frame_texture_count(void);
const Rml_Texture *rmlui_frame_texture(int index);
int rmlui_frame_released_texture_count(void);
uint32_t rmlui_frame_released_texture(int index);
void rmlui_frame_clear(void);

#ifdef __cplusplus
}
#endif

#endif
