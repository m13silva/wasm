// Linked into the Jai executable, not a separately instantiated WASM module.
// The same target, headers and ABI definitions MUST be used for the libraries.
#include <stddef.h>
#include <stdint.h>
#include <box2d/box2d.h>
#include "rmlui_shim.h"

_Static_assert(sizeof(void*) == 8, "Jai requires WASM64");
_Static_assert(sizeof(b2Pos) == sizeof(b2Vec2), "Bindings use single-precision positions");

// Fixed integer interface avoids relying on aggregate-return ABI to check ABI.
// Types: WorldDef, BodyDef, ShapeDef, Polygon, WorldId, BodyId, ShapeId,
// Vec2, Rot, Transform, Rml_Vertex, Rml_Draw_Command, Rml_Texture.
#define TYPES(X) \
    X(0, b2WorldDef) X(1, b2BodyDef) X(2, b2ShapeDef) \
    X(3, b2Polygon) X(4, b2WorldId) X(5, b2BodyId) X(6, b2ShapeId) \
    X(7, b2Vec2) X(8, b2Rot) X(9, b2Transform) \
    X(10, Rml_Vertex) X(11, Rml_Draw_Command) X(12, Rml_Texture)

uint64_t jai_abi_size(uint32_t type) {
    switch (type) {
#define SIZE_CASE(id, T) case id: return sizeof(T);
        TYPES(SIZE_CASE)
#undef SIZE_CASE
    default: return UINT64_MAX;
    }
}
uint64_t jai_abi_alignment(uint32_t type) {
    switch (type) {
#define ALIGN_CASE(id, T) case id: return _Alignof(T);
        TYPES(ALIGN_CASE)
#undef ALIGN_CASE
    default: return UINT64_MAX;
    }
}

static int same_name(const char* c, const char* jai, uint64_t length) {
    for (uint64_t i = 0; i < length; ++i) {
        if (!c[i] || c[i] != jai[i]) return 0;
    }
    return c[length] == 0;
}

// Names, not field indices: missing/reordered fields must not silently pass.
uint64_t jai_abi_world_offset(const char* name, uint64_t length) {
#define FIELD(member) if (same_name(#member, name, length)) return offsetof(b2WorldDef, member)
    FIELD(gravity); FIELD(restitutionThreshold); FIELD(restitutionIterations);
    FIELD(enableRestitutionPropagation); FIELD(hitEventThreshold);
    FIELD(contactHertz); FIELD(contactDampingRatio); FIELD(contactSpeed);
    FIELD(maximumLinearSpeed); FIELD(frictionCallback); FIELD(restitutionCallback);
    FIELD(enableSleep); FIELD(enableContinuous); FIELD(workerCount);
    FIELD(enqueueTask); FIELD(finishTask); FIELD(userTaskContext); FIELD(userData);
    FIELD(capacity); FIELD(internalValue);
#undef FIELD
    return UINT64_MAX;
}
