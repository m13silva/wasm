// rmlui_shim.cpp - implementacion del puente C para RmlUi 6.4.
#include "rmlui_shim.h"

#include <RmlUi/Core.h>

#include <chrono>
#include <cstdio>
#include <cstring>
#include <map>
#include <string>
#include <vector>

struct Rml_Context {
    Rml::Context* ctx = nullptr;
    Rml::ElementDocument* doc = nullptr;
    std::string name;
};

namespace {

std::chrono::steady_clock::time_point g_start_time;

class ShimSystem final : public Rml::SystemInterface {
public:
    double GetElapsedTime() override {
        return std::chrono::duration<double>(std::chrono::steady_clock::now() - g_start_time).count();
    }

    bool LogMessage(Rml::Log::Type type, const Rml::String& message) override {
        const char* tag = "INFO";
        if (type == Rml::Log::Type::LT_ERROR) tag = "ERROR";
        else if (type == Rml::Log::Type::LT_WARNING) tag = "WARN";
        std::fprintf(stderr, "[RmlUi %s] %s\n", tag, message.c_str());
        return true;
    }
};

struct Compiled_Geometry {
    std::vector<Rml::Vertex> vertices;
    std::vector<int> indices;
};

class ShimRender final : public Rml::RenderInterface {
public:
    std::vector<Rml_Vertex> frame_vertices;
    std::vector<Rml_Draw_Command> frame_commands;

    std::map<uint32_t, std::vector<unsigned char>> texture_pixels;
    std::vector<Rml_Texture> pending_textures;
    std::vector<uint32_t> released_textures;
    uint32_t next_texture = 1;

    bool scissor_enabled = false;
    int scissor_x = 0, scissor_y = 0, scissor_w = 0, scissor_h = 0;

    Rml::CompiledGeometryHandle CompileGeometry(Rml::Span<const Rml::Vertex> vertices, Rml::Span<const int> indices) override {
        auto* g = new Compiled_Geometry;
        g->vertices.assign(vertices.begin(), vertices.end());
        g->indices.assign(indices.begin(), indices.end());
        return reinterpret_cast<Rml::CompiledGeometryHandle>(g);
    }

    void RenderGeometry(Rml::CompiledGeometryHandle handle, Rml::Vector2f translation, Rml::TextureHandle texture) override {
        auto* g = reinterpret_cast<Compiled_Geometry*>(handle);
        if (!g) return;
        if (g->indices.empty()) return;

        int first = (int) frame_vertices.size();
        for (int idx : g->indices) {
            if (idx < 0 || idx >= (int) g->vertices.size()) continue;
            const Rml::Vertex& v = g->vertices[idx];
            Rml_Vertex out;
            out.x = v.position.x + translation.x;
            out.y = v.position.y + translation.y;
            out.u = v.tex_coord.x;
            out.v = v.tex_coord.y;
            out.r = v.colour.red   / 255.0f;
            out.g = v.colour.green / 255.0f;
            out.b = v.colour.blue  / 255.0f;
            out.a = v.colour.alpha / 255.0f;
            frame_vertices.push_back(out);
        }

        Rml_Draw_Command cmd{};
        cmd.first_vertex = first;
        cmd.vertex_count = (int) frame_vertices.size() - first;
        cmd.texture = (uint32_t) texture;
        cmd.scissor_enabled = scissor_enabled ? 1 : 0;
        cmd.scissor_x = scissor_x;
        cmd.scissor_y = scissor_y;
        cmd.scissor_w = scissor_w;
        cmd.scissor_h = scissor_h;
        frame_commands.push_back(cmd);
    }

    void ReleaseGeometry(Rml::CompiledGeometryHandle handle) override {
        delete reinterpret_cast<Compiled_Geometry*>(handle);
    }

    Rml::TextureHandle LoadTexture(Rml::Vector2i&, const Rml::String&) override {
        return 0; // el demo no usa imagenes; solo texturas generadas (fuentes)
    }

    Rml::TextureHandle GenerateTexture(Rml::Span<const Rml::byte> source, Rml::Vector2i source_dimensions) override {
        if (source.empty() || source_dimensions.x <= 0 || source_dimensions.y <= 0) return 0;

        uint32_t id = next_texture++;
        std::vector<unsigned char> pixels(source.begin(), source.end());
        texture_pixels[id] = std::move(pixels);

        Rml_Texture tex{};
        tex.id = id;
        tex.width = source_dimensions.x;
        tex.height = source_dimensions.y;
        tex.pixels = texture_pixels[id].data();
        pending_textures.push_back(tex);
        return (Rml::TextureHandle) id;
    }

    void ReleaseTexture(Rml::TextureHandle texture) override {
        if (texture) released_textures.push_back((uint32_t) texture);
    }

    void EnableScissorRegion(bool enable) override {
        scissor_enabled = enable;
    }

    void SetScissorRegion(Rml::Rectanglei region) override {
        scissor_x = region.Left();
        scissor_y = region.Top();
        scissor_w = region.Width();
        scissor_h = region.Height();
    }
};

ShimSystem g_system;
ShimRender g_render;
bool g_initialised = false;
std::string g_version;

} // namespace

extern "C" {

int rmlui_init(void) {
    if (g_initialised) return 1;
    g_start_time = std::chrono::steady_clock::now();

    Rml::SetSystemInterface(&g_system);
    Rml::SetRenderInterface(&g_render);
    if (!Rml::Initialise()) return 0;

    g_version = Rml::GetVersion();
    g_initialised = true;
    return 1;
}

void rmlui_shutdown(void) {
    if (!g_initialised) return;
    Rml::Shutdown();
    g_initialised = false;
    g_render.frame_vertices.clear();
    g_render.frame_commands.clear();
    g_render.texture_pixels.clear();
    g_render.pending_textures.clear();
    g_render.released_textures.clear();
}

const char* rmlui_version(void) {
    return g_version.c_str();
}

Rml_Context* rmlui_context_create(const char* name, int width, int height) {
    if (!g_initialised || !name) return nullptr;
    auto* c = new Rml_Context;
    c->name = name;
    c->ctx = Rml::CreateContext(name, Rml::Vector2i(width, height));
    if (!c->ctx) {
        delete c;
        return nullptr;
    }
    return c;
}

void rmlui_context_destroy(Rml_Context* c) {
    if (!c) return;
    if (c->ctx) {
        if (c->doc) c->ctx->UnloadDocument(c->doc);
        Rml::RemoveContext(c->name);
    }
    delete c;
}

void rmlui_context_set_dimensions(Rml_Context* c, int width, int height) {
    if (c && c->ctx) c->ctx->SetDimensions(Rml::Vector2i(width, height));
}

int rmlui_context_load_document(Rml_Context* c, const char* path) {
    if (!c || !c->ctx || !path) return 0;
    c->doc = c->ctx->LoadDocument(path);
    if (!c->doc) return 0;
    c->doc->Show();
    return 1;
}

void rmlui_context_update(Rml_Context* c) {
    if (c && c->ctx) c->ctx->Update();
}

void rmlui_context_render(Rml_Context* c) {
    g_render.frame_vertices.clear();
    g_render.frame_commands.clear();
    if (c && c->ctx) c->ctx->Render();
}

void rmlui_context_mouse_move(Rml_Context* c, int x, int y, int mods) {
    if (c && c->ctx) c->ctx->ProcessMouseMove(x, y, mods);
}

void rmlui_context_mouse_down(Rml_Context* c, int button, int mods) {
    if (c && c->ctx) c->ctx->ProcessMouseButtonDown(button, mods);
}

void rmlui_context_mouse_up(Rml_Context* c, int button, int mods) {
    if (c && c->ctx) c->ctx->ProcessMouseButtonUp(button, mods);
}

void rmlui_context_mouse_wheel(Rml_Context* c, float delta, int mods) {
    if (c && c->ctx) c->ctx->ProcessMouseWheel(delta, mods);
}

void rmlui_context_key_down(Rml_Context* c, int key, int mods) {
    if (c && c->ctx) c->ctx->ProcessKeyDown((Rml::Input::KeyIdentifier) key, mods);
}

void rmlui_context_key_up(Rml_Context* c, int key, int mods) {
    if (c && c->ctx) c->ctx->ProcessKeyUp((Rml::Input::KeyIdentifier) key, mods);
}

void rmlui_context_text(Rml_Context* c, const char* utf8) {
    if (c && c->ctx && utf8) c->ctx->ProcessTextInput(Rml::String(utf8));
}

int rmlui_load_font(const char* path) {
    if (!g_initialised || !path) return 0;
    return Rml::LoadFontFace(path) ? 1 : 0;
}

void rmlui_set_element_text(Rml_Context* c, const char* id, const char* text) {
    if (!c || !c->doc || !id) return;
    Rml::Element* el = c->doc->GetElementById(id);
    if (el) el->SetInnerRML(text ? text : "");
}

void rmlui_set_element_class(Rml_Context* c, const char* id, const char* class_name, int enable) {
    if (!c || !c->doc || !id || !class_name) return;
    Rml::Element* el = c->doc->GetElementById(id);
    if (el) el->SetClass(class_name, enable != 0);
}

int rmlui_frame_vertex_count(void) {
    return (int) g_render.frame_vertices.size();
}

const Rml_Vertex* rmlui_frame_vertices(void) {
    return g_render.frame_vertices.empty() ? nullptr : g_render.frame_vertices.data();
}

int rmlui_frame_command_count(void) {
    return (int) g_render.frame_commands.size();
}

const Rml_Draw_Command* rmlui_frame_command(int index) {
    if (index < 0 || index >= (int) g_render.frame_commands.size()) return nullptr;
    return &g_render.frame_commands[index];
}

int rmlui_frame_texture_count(void) {
    return (int) g_render.pending_textures.size();
}

const Rml_Texture* rmlui_frame_texture(int index) {
    if (index < 0 || index >= (int) g_render.pending_textures.size()) return nullptr;
    // Refrescar punteros por si el mapa crecio.
    for (auto& tex : g_render.pending_textures) {
        auto it = g_render.texture_pixels.find(tex.id);
        if (it != g_render.texture_pixels.end()) tex.pixels = it->second.data();
    }
    return &g_render.pending_textures[index];
}

int rmlui_frame_released_texture_count(void) {
    return (int) g_render.released_textures.size();
}

uint32_t rmlui_frame_released_texture(int index) {
    if (index < 0 || index >= (int) g_render.released_textures.size()) return 0;
    return g_render.released_textures[index];
}

void rmlui_frame_clear(void) {
    g_render.frame_vertices.clear();
    g_render.frame_commands.clear();
    g_render.pending_textures.clear();
    for (uint32_t id : g_render.released_textures) g_render.texture_pixels.erase(id);
    g_render.released_textures.clear();
}

} // extern "C"
