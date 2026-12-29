# Direct Jai WASM64 integration — in progress

**Box2D end-to-end execution passed.** See
[Cómo se hizo funcionar WASM64](COMO_FUNCIONO_WASM64.md) for the verified run,
reproduction commands, linkage details and failures resolved along the way.

The workflow compiles the supplied Box2D Windows sources remotely with Clang's
`wasm64-unknown-unknown` target. It does not use Emscripten, WASI SDK or Odin.
The source snapshot is checksummed; the stale parent Box2D gitlink is not used.

Download the **jai-wasm64-box2d-intermediate** artifact from the new workflow, then:

```powershell
./jai/run.ps1 -Artifacts ./artifacts/<download-directory>
```

Only official Jai and Node run locally. Jai generates and links the executable
with Walloc, the full supplied Box2D binding, a C support archive, and an ABI
archive built with the same headers/flags as Box2D. The `.mjs` instantiates
**Jai's** `out/jai.wasm`, rejecting every unrecognized import.

Before any struct-returning Box2D function is called, the application compares
C/Jai sizes of the simulation types and every WorldDef field offset. It then
runs three falling-box/ground collision simulations, destroys each world and
checks outstanding Box2D bytes and Jai dynamic allocation.

This does **not** yet establish RmlUi/FreeType support. Their Windows bindings
are not being replaced. A compatible C/C++ runtime for their WASM64 build,
including FreeType's nonlocal error handling, is still required.
The old `ci/wasm/CMakeLists.txt`, `package.mjs`, `test.mjs`, `README.md` and
`ARTIFACTS.md` describe the rejected Emscripten pipeline; the new workflow does
not execute them. Its artifacts are deliberately named intermediate.
