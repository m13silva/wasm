# GitHub Actions: bibliotecas WASM64 descargables

Workflow: `.github/workflows/wasm-libraries.yml` → **WASM64 libraries**.

1. Sube estos archivos junto con `examples/rmlui-jai/shim/` y `examples/jai_box2d/inlines.c` a tu repositorio GitHub.
2. En **Actions → WASM64 libraries → Run workflow**, ejecútalo. El disparo manual necesita que el workflow esté en la rama por defecto. También se ejecuta al hacer push con cambios en sus rutas.
3. Tras completarse, abre el run y descarga **wasm64-libraries-emscripten-7.0.5** en **Artifacts**.
4. Extrae el ZIP de GitHub y luego `wasm64-libraries.tar.gz`.

Todo Emscripten se descarga en el runner, no en tu equipo. Los checkouts de Box2D, RmlUi, FreeType, emsdk y las acciones están fijados a commits; Emscripten está fijado a 7.0.5. No usa los árboles `vendor/` locales, no descarga Jai y no requiere secrets propios ni permisos de escritura. Los artifacts se publican solamente si la compilación y las pruebas `.mjs` terminan correctamente; se conservan 30 días.

Consulta `ARTIFACTS.md` para contenido y límites de integración. **Se comprueba el enlace de las bibliotecas y su ejecución WASM64, no su enlace con Jai.**

## Reproducir en un entorno con emsdk activado

Coloca las revisiones fijadas por el workflow en `.ci-deps/box2d`, `.ci-deps/RmlUi` y `.ci-deps/freetype`:

```sh
emcmake cmake -S ci/wasm -B out/wasm64 -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_C_FLAGS='-sMEMORY64=1' \
  -DCMAKE_CXX_FLAGS='-sMEMORY64=1 -fno-exceptions -fno-rtti' \
  -DCMAKE_EXE_LINKER_FLAGS='-sMEMORY64=1'
cmake --build out/wasm64 --target wasm_smoke --parallel 2
node ci/wasm/test.mjs out/wasm64/smoke.mjs
```

Este workflow es una fábrica de dependencias con CMake/Emscripten; no sustituye el grafo incremental de Builder ni ejecuta su prueba Jai local.
