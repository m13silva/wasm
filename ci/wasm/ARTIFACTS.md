# Box2D + RmlUi + FreeType — WASM64

Este paquete contiene bibliotecas estáticas **WASM64**, no DLLs Windows ni WASM32:

- `lib/libbox2d.a`, incluidas las funciones inline expuestas por `inlines.c`.
- `lib/librmlui.a` (Core, con motor de fuentes FreeType).
- `lib/libfreetype.a` (sin zlib, bzip2, PNG, HarfBuzz, Brotli ni HVF).
- `lib/librmlui_shim.a` (puente C para Jai).
- `include/`: headers de las versiones exactas compiladas.
- `runtime/`: headers C/C++ y bibliotecas WASM64 generadas por Emscripten.
- `tests/`: módulo enlazado `smoke.mjs` + `smoke.wasm` y prueba `test.mjs`.
- `manifest.json`: commits, versión de Emscripten y opciones ABI.
- `licenses/`, `SHA256SUMS`.

## Verificar después de descargar

Con Node 24.14.1 o compatible con Memory64, desde la raíz extraída:

```sh
node tests/test.mjs tests/smoke.mjs
```

La prueba ejecuta una simulación Box2D, inicializa FreeType, carga y renderiza un documento RML mediante el puente C y comprueba punteros de 64 bits. No requiere tener Emscripten instalado para ejecutarla.

## Usar desde Jai

Estas `.a` son **entradas de enlace**, no módulos WASM instanciables por sí solos. Se compilaron sin SIMD, sin pthreads, sin excepciones y sin RTTI. Usa un solo worker en Box2D. Conserva estos ajustes y la versión de Emscripten de `manifest.json` para el enlace final.

El paso pendiente de la integración Jai es generar su objeto WASM64 y enlazarlo con `em++ -sMEMORY64=1`, las bibliotecas y los imports de Jai. Un orden de enlace convencional es: objeto de la aplicación, `librmlui_shim.a`, `librmlui.a`, `libfreetype.a`, `libbox2d.a`. Para consumidores C++ define `RMLUI_STATIC_LIB` y `BOX2D_DISABLE_SIMD`.

**El paquete no incluye Jai y el CI no verifica el enlace con Jai.** No basta con añadir estas bibliotecas al linker de Jai sin resolver el runtime/imports de Emscripten. El directorio `runtime/` no es un SDK completo ni convierte esos archivos en bibliotecas freestanding: se entrega para identificar y disponer de los headers y runtimes realmente utilizados. El enlace final recomendado sigue necesitando Emscripten, aunque ejecutar el smoke test descargado no.

Los bindings Jai deben corresponder a los headers incluidos; no asumas que los bindings Windows de otra revisión tienen la misma API/ABI. Las bibliotecas fueron compiladas en Linux para el destino WebAssembly, no para el ABI nativo de Linux.
