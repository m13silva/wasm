# wasm

- [Cómo se hizo funcionar Box2D con Jai y WASM64](jai/COMO_FUNCIONO_WASM64.md)
- [Direct Jai integration](jai/README.md)

Box2D passed the direct Jai + Walloc execution test. FreeType also passed real
font loading/rasterization through a C test helper called by Jai. RmlUi and its
C++ bridge are still pending; the old Emscripten pipeline is not the validated
Jai path.
