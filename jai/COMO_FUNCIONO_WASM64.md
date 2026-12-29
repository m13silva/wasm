# Cómo se hizo funcionar Box2D con Jai y WASM64

## Resultado comprobado

Box2D funciona en un ejecutable WASM64 **generado y enlazado por Jai oficial**,
con el binding suministrado y Walloc. No depende de un loader Emscripten, WASI
ni del runtime de Odin. FreeType también pasó carga y rasterización desde un
helper C llamado por Jai; **RmlUi y su puente C++ todavía no están integrados**.

## Estado más reciente y artifacts compatibles con los scripts actuales

- Fuentes C y FreeType: commit `e144a2fc9f7d05ed3c0ee36593fcbc18f8804c70`.
- [Actions 52589158964](https://github.com/m13silva/wasm/actions/runs/52589158964):
  compilación remota correcta de Box2D, FreeType, soporte, ABI y tests C.
- Jai compiló/enlazó localmente esos artifacts; Node **v24.14.1** ejecutó el
  resultado y completó las pruebas. Actions no ejecuta Jai ni Node por nosotros.
- `FT_Init_FreeType`, `FT_New_Face`, `FT_Set_Pixel_Sizes`, `FT_Load_Char` y
  `FT_Done_FreeType` se ejecutan realmente en `ci/wasm/freetype_test.c`.
  Se exige bitmap de grises no vacío, cobertura no nula y avance positivo de
  la letra `A`, además de cero bytes del allocator FreeType tras destruirlo.
  La prueba se repite tres veces y exige cero handles de archivos abiertos.
- También se comprueba `calloc` a cero, preservación de datos con `realloc`,
  rechazo de overflow y conservación del bloque antiguo si `realloc` falla.

El resultado actual añade a la salida histórica mostrada abajo:

```text
WASM64 native setjmp/longjmp result=0
FREETYPE_JAI_WASM64 result=0
FREETYPE_JAI_WASM64 result=0
FREETYPE_JAI_WASM64 result=0
PASS: native WASM SjLj, FreeType font loading/rasterization, zero outstanding FreeType bytes and asset handles
```

### Referencia histórica: primera prueba Box2D

Referencia reproducible: commit `c3404b80a484808382914d6f3a0df40886031e12`;
[Actions 52584159205](https://github.com/m13silva/wasm/actions/runs/52584159205).
Ese run compiló C en remoto. La compilación Jai y la ejecución Node se hicieron
localmente; **Actions no ejecutó Jai**.

Salida de `node jai/test.mjs`, repetida al escribir este documento:

```text
WorldDef size=120 internal=1152023 gravity=0,-10
Simulation 0: final position=-0.010345,0.49991
WorldDef size=120 internal=1152023 gravity=0,-10
Simulation 1: final position=-0.010345,0.49991
WorldDef size=120 internal=1152023 gravity=0,-10
Simulation 2: final position=-0.010345,0.49991
BOX2D_JAI_WASM64 result=0
PASS: direct Jai WASM64, Box2D binding, Walloc, three simulations, zero outstanding Box2D bytes
```

Esto verifica el recorrido de la prueba, no todas las funciones del binding.

## 1. Separar la biblioteca del ejecutable

```text
Actions: fuentes C → Clang wasm64 → objetos → archivos .a
Local:   programa Jai + binding + archivos .a + walloc.o → Jai/lld → jai.wasm
Node:    imports explícitos → main de jai.wasm → comprobaciones y simulación
```

El `.mjs` no es un compilador ni un sustituto del programa Jai: instancia su
ejecutable y proporciona solamente los servicios del host declarados.

## 2. Usar las fuentes correctas y un solo target

El gitlink antiguo apuntaba a Box2D 3.1.1, pero las fuentes locales utilizadas
por el binding Windows eran 3.2.0. Se guardó un snapshot de esas fuentes en
`ci/wasm/sources/box2d-windows.tar.gz`, con SHA256:

```text
b4bbb25b185314a21676421d326594967ad72ff7865e116db21e5ab24be960b0
```

`ci/wasm/build-freestanding.sh` comprueba el hash y compila cada `.c`, incluido
`examples/jai_box2d/inlines.c`, con Clang 19 instalado **solo en Actions**:

```text
--target=wasm64-unknown-unknown -O2 -std=c17 -ffreestanding
-ffp-contract=off -fvisibility=hidden -ffunction-sections -fdata-sections
-mbulk-memory -DBOX2D_DISABLE_SIMD -DNDEBUG
```

Los includes explícitos están en el script. No se deben mezclar objetos
WASM32, bibliotecas nativas Windows ni archivos de otro runtime con este enlace.
La prueba es monohilo (`workerCount = 0`).

## 3. Resolver dependencias reales, no ocultar imports

`-ffreestanding` no implementa libc. Fue necesario aportar las funciones
usadas por Box2D:

- `freestanding/support.c`: memoria, cadenas, `qsort` por heapsort y operaciones
  matemáticas mediante builtins. Se compila con `-fno-builtin` para evitar que
  las implementaciones de memoria se conviertan en llamadas a sí mismas.
- `freestanding/format.c`: wrappers C de `printf`, `snprintf` y `vsnprintf`
  sobre `mpaland/printf`, fijado a
  `2b2507fbfffe16103d5b97182787b037fbb58cc6`.
- El formateador necesita conversión de `long double` binario de 128 bits:
`__trunctfdf2`, que a su vez necesitó `__ashlti3` y `__lshrti3`.
  Se compilan sus implementaciones de LLVM compiler-rt, fijado a
  `cd708029e0b2869e80abe31ddb175f7c35361f90`.
- La salida de caracteres usa el import explícito `jai_host_putchar`.

Todo ello entra en `libjai_support.a`. Las licencias de terceros se incluyen
en el artifact. Es un soporte limitado a esta integración, **no una libc
completa** ni garantía de compatibilidad de todos los formatos de printf.

## 4. Conservar el enlace oficial de Jai y el contrato del allocator

`jai/build.jai` sigue el ejemplo oficial `examples/wasm`:

- `.EXECUTABLE`, backend `.LLVM`, destino `.WASM`, CPU `.CUSTOM`.
- Feature `+bulk-memory`, sin dividir módulos LLVM.
- Remapeo de `Default_Allocator` a `Walloc`.
- Enlace con `inputs/walloc.o`, `inputs/libjai_support.a` y stack de 524288 bytes.
- Box2D entra **una sola vez**, mediante el `#library` del binding.

`jai/run.ps1` copia `libbox2d.a` a `jai/out/box2d.so` y `libjai_abi.a` a
`jai/out/jai_abi.so`: esos nombres satisfacen las rutas de los bindings;
el contenido sigue siendo un archivo estático, no una biblioteca ELF dinámica.

Antes de crear un mundo, `main.jai` instala callbacks `#c_call` de Box2D.
Reservan con Walloc, alinean la dirección y guardan el puntero original para
liberarlo correctamente. No es válido liberar directamente la dirección
ajustada. El `aligned_alloc` de respaldo hace trap si se usa por error: no es
un allocator funcional y no debe alcanzarse en esta configuración.

## 5. Comprobar ABI antes de simular

Compilar y enlazar no basta: el intento anterior imprimía una versión, pero
terminaba con IDs cero y `memory access out of bounds`.

`ci/wasm/abi_layout.c` se compila con las mismas cabeceras y flags de Box2D.
Antes de llamar a APIs que devuelven structs, `main.jai` compara los tamaños
C/Jai de los tipos usados y todos los offsets de `WorldDef` mediante
`modules/Abi.jai`. Estas comprobaciones son parciales; la ejecución posterior
también es necesaria para probar el paso de argumentos y retornos.

Después crea suelo y cuerpo dinámico, ejecuta 240 pasos de 1/60 s con cuatro
subpasos, exige una altura final entre 0.45 y 0.65, destruye el mundo y exige
`b2GetByteCount() == 0`. Repite tres veces. También reserva y libera un array
dinámico Jai. Esto no equivale a un detector general de fugas de Walloc.

`jai/test.mjs` exige resultado cero y punteros de 8 bytes, y rechaza cualquier
import desconocido. Los únicos imports actuales son:

```text
env.report_result
env.wasm_write_string
env.wasm_debug_break
env.jai_host_putchar
```

Con FreeType se añaden `env.jai_host_getenv` y los cinco imports explícitos
`env.jai_host_file_open/read/seek/tell/close`. El host también implementa y prueba
`jai_host_file_write`, pero este ejecutable no lo necesita y el linker lo elimina.
La lista anterior corresponde al ejecutable histórico Box2D; ninguna función
de libc ni builtin queda delegada a un fallback JavaScript.

No hay `Proxy`, aceptación indiscriminada de imports ni funciones vacías de
libc para hacer pasar la prueba. `wasm_debug_break` lanza un error.

## 6. Reproducir en Windows

Requisitos locales: Jai oficial con `examples/wasm/walloc.o`, Node con soporte
WASM64/memory64 y GitHub CLI autenticado para descargar artifacts. No se
instala ni ejecuta un compilador C/C++ local.

Desde `C:/proyectos/wasm`, usando un directorio de descarga nuevo:

```powershell
gh run download 52589158964 --repo m13silva/wasm --name jai-wasm64-box2d-intermediate --dir artifacts/jai-wasm64-52589158964
./jai/run.ps1 -Artifacts ./artifacts/jai-wasm64-52589158964
node --test ./jai/asset-filesystem.test.mjs
```

Si Jai está en otra ubicación:

```powershell
./jai/run.ps1 -Artifacts ./artifacts/jai-wasm64-52589158964 -Jai D:/jai/bin/jai.exe
```

El script prepara las entradas, compila/enlaza Jai y ejecuta Node. Debe acabar
con `PASS` y generar `jai/out/test.ok`. Ese archivo es solo un marcador:
para validar de nuevo hay que ejecutar la prueba, no confiar en uno antiguo.

Los artifacts tienen retención de 30 días. Si el run ya no permite descargarlos,
reconstruir el commit más reciente indicado arriba en Actions; no sustituirlos por los antiguos
artifacts Emscripten. El workflow actual también permite `workflow_dispatch`.

## Fallos encontrados y correcciones

| Síntoma | Corrección aplicada |
| --- | --- |
| El artifact funciona con su loader Emscripten, pero no con Jai | Compilar objetos freestanding WASM64 y dejar el enlace final a Jai. |
| Versión correcta, IDs cero o acceso fuera de memoria | No aceptar imprimir la versión como prueba; usar fuentes correspondientes y verificar ABI y simulación. No se aisló una causa única del crash antiguo. |
| `Unsupported import: vsnprintf` / `printf` / `snprintf` | Compilar formateo real dentro del archivo de soporte. |
| `Unsupported import: __trunctfdf2` | Incluir conversión binario128→double de compiler-rt. |
| `Unsupported import: __ashlti3` / `__lshrti3` | Incluir también sus dependencias reales de desplazamiento de 128 bits. |
| Riesgo de duplicar Box2D en el enlace | Mantener su entrada exclusivamente en el `#library` del binding. |
| Warning de ruta del runtime Visual Studio | En esta ejecución WASM Jai terminó con código 0; el criterio fue enlace y prueba Node, no instalar Visual Studio por ese warning. |

## Lo que falta para RmlUi/FreeType

La carga/rasterización FreeType descrita al principio ya pasó. Se conservan a
continuación los detalles del desbloqueo y lo que falta para **RmlUi**.

**Avance posterior al run de referencia:** el run
[52586972813](https://github.com/m13silva/wasm/actions/runs/52586972813)
ya compiló también FreeType para `wasm64-unknown-unknown`. Su biblioteca de
soporte `libjai_sjlj.a` se enlazó con Jai y pasó una prueba real de
`setjmp/longjmp`, sin imports adicionales ni runtime Emscripten. Compilar
FreeType en ese punto todavía no demostraba su carga/rasterización: esa prueba
pasó después con el run 52589158964 y requiere los artifacts nuevos, no los del
run histórico de Box2D.

### Cómo se resolvió setjmp/longjmp

Se usa el lowering nativo de LLVM 19 para WebAssembly:
`-mexception-handling -mllvm -wasm-enable-sjlj`. Los símbolos
`__wasm_setjmp`, `__wasm_setjmp_test` y `__wasm_longjmp` de
`ci/wasm/freestanding/sjlj.c` implementan su contrato: identifican la invocación
de la función y la etiqueta de retorno, y lanzan el tag nativo `C_LONGJMP` de
LLVM con un payload `{puntero al entorno, valor}`. No guardan registros de una
CPU nativa ni solicitan que JavaScript finja el salto.

`jmp_buf` usa punteros de 64 bits y el payload comienza en el offset 16.
`sjlj_test.c` verifica el salto desde otra función, que `longjmp(buf, 0)` retorna
1, la conservación de una variable `volatile` y el rethrow a través de otra
función con un `setjmp` activo que no es el destino del salto. La llamada Jai
recibe cero como resultado. Esto requiere soporte de excepciones WASM en el
motor además de memory64; no implica soporte de excepciones C++.

### Allocator y archivos para FreeType

FreeType requiere además `realloc`; el `malloc/free` original de Walloc no
proporciona a este código un tamaño anterior consultable. Se añadió una familia
separada `jai_c_malloc/calloc/realloc/free`, con cabecera propia y Walloc debajo,
sin reinterpretar los bloques de Walloc de otros consumidores.
`jai_freetype_stdlib.h` adapta las macros `ft_smalloc`, `ft_scalloc`,
`ft_srealloc` y `ft_sfree` mediante el punto de configuración documentado
`FT_CONFIG_STANDARD_LIBRARY_H`. No cambia las fuentes vendorizadas ni las
opciones de drivers/fuentes; es una adaptación explícita del allocator.

El filesystem de assets es de solo lectura. `files.c` implementa los streams C
necesarios con handles privados y `asset-filesystem.mjs` hace lecturas y seeks
reales sobre los bytes de los assets suministrados. No expone todo el disco del
host. Rechaza modos de escritura en assets; las salidas 1 y 2 sí escriben al
host. `getenv` consulta un import explícito y `__multi3` se obtiene del mismo
compiler-rt fijado. Los tests Node cubren lecturas, seeks, EOF, errores, cierre,
salida y consulta del entorno.

### Pendiente de C++ y prueba de RmlUi

Se reutilizan el target, el flujo Actions→archivo→Jai, Walloc y la validación
estricta. Pero Box2D no resolvió automáticamente el runtime de C++:

- RmlUi requiere biblioteca estándar C++ y servicios C compatibles.
- FreeType utiliza `setjmp/longjmp` reales; su soporte nativo ya está probado,
  no se reemplazó por no-ops.
- Hay que conservar fuentes/opciones de los bindings Windows, comprobar sus
  structs y callbacks y ejecutar una prueba real desde Jai.

El workflow descarga ambas revisiones fijadas y ya compila FreeType, pero
**todavía no compila RmlUi**.
Los antiguos helpers y documentos Emscripten de `ci/wasm` no describen el
camino que pasó esta prueba y no son invocados por el nuevo workflow.

### Base Windows revisada para la adaptación de RmlUi

Se revisaron `C:/proyectos/builder/examples/rmlui-jai/build_native.cmd`, su
`CMakeLists.txt` y el puente `shim/rmlui_shim.{h,cpp}`:

- El `.cmd` invoca CMake/Ninja en Release con `cl` para C y C++.
- El CMake exige C++20, bibliotecas estáticas y runtime MSVC `MultiThreaded`.
  Este último ajuste es específico de Windows, no se traslada a WASM.
- FreeType tiene desactivados Zlib, Bzip2, PNG, HarfBuzz y Brotli.
- RmlUi usa el motor de fuentes FreeType, sin samples, Lua, Lottie, SVG ni
  precompiled headers; los tests están desactivados.
- El target estático `rmlui_shim` enlaza con `rmlui_core` y FreeType. Implementa
  las interfaces virtuales de RmlUi en C++ y expone a Jai una API C con listas
  de vértices, comandos y texturas. Ese puente se conserva, no se sustituye.
- Las dos copias del puente ya presentes en `examples/rmlui-jai/shim` de este
  repositorio coinciden byte a byte (SHA256) con las de Windows.
- Los árboles Git locales de RmlUi y FreeType no presentan cambios ni archivos
  no rastreados al comprobarlos. Sus HEAD coinciden con las revisiones fijadas
  en Actions: `92f0143424a417d6566a2cd037b747b636c6ca8a` y
  `4fc22c56fca863d74aba9208c31e15aac4299d1d`, respectivamente. Esto comprueba
  su estado actual, no que nunca hayan tenido modificaciones.

El puente también utiliza `std::chrono::steady_clock` y `fprintf(stderr, ...)`;
la adaptación necesita servicios reales de reloj y salida, además de C++ y
acceso a documentos/fuentes. Que el puente sea una API C no elimina esas
dependencias internas de C++.
