#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
cc=${CC:-clang-19}
ar=${AR:-llvm-ar-19}
nm=${NM:-llvm-nm-19}
out=out/jai-wasm64
mkdir -p "$out/objects" "$out/lib" "$out/include"
source_archive=ci/wasm/sources/box2d-windows.tar.gz
sha256sum -c "$source_archive.sha256"
mkdir -p .ci-deps/box2d-windows
tar -xzf "$source_archive" -C .ci-deps/box2d-windows
source_root=.ci-deps/box2d-windows
flags=(--target=wasm64-unknown-unknown -O2 -std=c17 -ffreestanding
       -ffp-contract=off -fvisibility=hidden -ffunction-sections -fdata-sections
       -mbulk-memory -DBOX2D_DISABLE_SIMD -DNDEBUG
       -Ici/wasm/freestanding/include -I"$source_root/include")
"$cc" --version | tee "$out/compiler.txt"
# One object per translation unit; no native compiler, emcc, em++ or final link.
for source in "$source_root"/src/*.c examples/jai_box2d/inlines.c; do
    object="$out/objects/$(basename "${source%.c}").o"
    "$cc" "${flags[@]}" -c "$source" -o "$object"
done
"$ar" rcs "$out/lib/libbox2d.a" "$out"/objects/*.o
"$cc" "${flags[@]}" -fno-builtin -c ci/wasm/freestanding/support.c -o "$out/support.o"
"$cc" "${flags[@]}" -I.ci-deps/printf -c .ci-deps/printf/printf.c -o "$out/printf.o"
"$cc" "${flags[@]}" -I.ci-deps/printf -c ci/wasm/freestanding/format.c -o "$out/format.o"
"$ar" rcs "$out/lib/libjai_support.a" "$out/support.o" "$out/printf.o" "$out/format.o"
mkdir -p "$out/licenses"
cp .ci-deps/printf/LICENSE "$out/licenses/printf-LICENSE"
"$cc" "${flags[@]}" -Iexamples/rmlui-jai/shim -c ci/wasm/abi_layout.c -o "$out/abi.o"
"$ar" rcs "$out/lib/libjai_abi.a" "$out/abi.o"
cp -R "$source_root/include/box2d" "$out/include/"
"$nm" --undefined-only "$out/lib/libbox2d.a" > "$out/undefined-symbols.txt"
"$cc" "${flags[@]}" -S -emit-llvm "$source_root/src/types.c" -o "$out/types.ll"
grep -q 'target triple = "wasm64-unknown-unknown"' "$out/types.ll"
cp "$source_archive.sha256" "$out/source-sha256.txt"
cat > "$out/STATUS.txt" <<'STATUS'
Target: wasm64-unknown-unknown, single-threaded, float positions.
Box2D: compiled from the supplied Windows source snapshot, not its stale gitlink.
Final link: Jai executable + Walloc. No generated Emscripten loader.
This archive is NOT yet certified compatible with the Jai binding.
undefined-symbols.txt lists unresolved references, including inter-object ones.
RmlUi/FreeType and C/C++ runtime: NOT BUILT by this intermediate build.
Do not interpret successful archive compilation as an end-to-end Jai test.
STATUS
