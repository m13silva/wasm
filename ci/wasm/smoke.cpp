#include <box2d/box2d.h>
#include <ft2build.h>
#include FT_FREETYPE_H
#include "rmlui_shim.h"

#include <cstdint>
#include <cstdio>

static_assert(sizeof(void*) == 8, "Smoke test and libraries must be WASM64");
static_assert(sizeof(std::size_t) == 8, "WASM64 requires a matching libc ABI");

extern "C" {
int smoke_pointer_size() { return sizeof(void*); }

std::uint64_t smoke_address() {
    static int marker = 42;
    return reinterpret_cast<std::uintptr_t>(&marker);
}

int smoke_box2d() {
    b2WorldDef definition = b2DefaultWorldDef();
    definition.gravity = {0.0f, -10.0f};
    definition.workerCount = 1;
    b2WorldId world = b2CreateWorld(&definition);
    if (!b2World_IsValid(world)) return 1;
    b2BodyDef body_definition = b2DefaultBodyDef();
    body_definition.type = b2_dynamicBody;
    b2BodyId body = b2CreateBody(world, &body_definition);
    b2ShapeDef shape_definition = b2DefaultShapeDef();
    b2Circle circle = {{0.0f, 0.0f}, 0.5f};
    b2CreateCircleShape(body, &shape_definition, &circle);
    for (int i = 0; i < 60; ++i) b2World_Step(world, 1.0f / 60.0f, 4);
    const b2Vec2 velocity = b2Body_GetLinearVelocity(body);
    const int result = velocity.y < -5.0f ? 0 : 2;
    b2DestroyWorld(world);
    return result;
}

int smoke_freetype() {
    FT_Library library = nullptr;
    if (FT_Init_FreeType(&library)) return 1;
    FT_Int major = 0, minor = 0, patch = 0;
    FT_Library_Version(library, &major, &minor, &patch);
    FT_Done_FreeType(library);
    return major >= 2 ? 0 : 2;
}

int smoke_rmlui() {
    if (!rmlui_init()) return 1;
    Rml_Context* context = rmlui_context_create("wasm64-smoke", 320, 200);
    if (!context) {
        rmlui_shutdown();
        return 2;
    }
    int result = 0;
    std::FILE* file = std::fopen("/smoke.rml", "wb");
    if (!file) result = 3;
    else {
        const char document[] =
            "<rml><head><title>WASM64 smoke</title></head>"
            "<body style=\"width: 320px; height: 200px; background-color: #123456;\">"
            "<div style=\"width: 80px; height: 40px; background-color: #abcdef;\"></div>"
            "</body></rml>";
        if (std::fwrite(document, 1, sizeof(document) - 1, file) != sizeof(document) - 1) result = 4;
        if (std::fclose(file) != 0) result = 5;
        if (!result && !rmlui_context_load_document(context, "/smoke.rml")) result = 6;
        if (!result) {
            rmlui_context_update(context);
            rmlui_context_render(context);
            if (rmlui_frame_vertex_count() <= 0 || rmlui_frame_command_count() <= 0) result = 7;
        }
    }
    rmlui_context_destroy(context);
    rmlui_frame_clear();
    rmlui_shutdown();
    std::remove("/smoke.rml");
    return result;
}
}
