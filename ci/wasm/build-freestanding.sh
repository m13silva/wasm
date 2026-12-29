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
"$cc" "${flags[@]}" -fno-builtin -c ci/wasm/freestanding/strings.c -o "$out/strings.o"
"$cc" "${flags[@]}" -fno-builtin -c ci/wasm/freestanding/files.c -o "$out/files.o"
"$cc" "${flags[@]}" -fno-builtin -c ci/wasm/freestanding/allocator.c -o "$out/allocator.o"
"$cc" "${flags[@]}" -fno-builtin -c ci/wasm/freestanding/environment.c -o "$out/environment.o"
"$cc" "${flags[@]}" -I.ci-deps/printf -c .ci-deps/printf/printf.c -o "$out/printf.o"
"$cc" "${flags[@]}" -I.ci-deps/printf -c ci/wasm/freestanding/format.c -o "$out/format.o"
# WASM64 long double is IEEE binary128. printf's %L conversion needs this
# genuine compiler-rt builtin; never replace it with a dummy JS import.
rt=.ci-deps/compiler-rt-builtins
mkdir -p "$rt"
llvm_ref=cd708029e0b2869e80abe31ddb175f7c35361f90
for file in trunctfdf2.c ashlti3.c lshrti3.c multi3.c fp_trunc_impl.inc fp_trunc.h fp_lib.h int_lib.h int_types.h int_util.h int_endianness.h int_math.h; do
    curl --fail --location --retry 3 --silent --show-error \
        "https://raw.githubusercontent.com/llvm/llvm-project/$llvm_ref/compiler-rt/lib/builtins/$file" -o "$rt/$file"
done
"$cc" "${flags[@]}" -I"$rt" -c "$rt/trunctfdf2.c" -o "$out/trunctfdf2.o"
"$cc" "${flags[@]}" -I"$rt" -c "$rt/ashlti3.c" -o "$out/ashlti3.o"
"$cc" "${flags[@]}" -I"$rt" -c "$rt/lshrti3.c" -o "$out/lshrti3.o"
"$cc" "${flags[@]}" -I"$rt" -c "$rt/multi3.c" -o "$out/multi3.o"
"$ar" rcs "$out/lib/libjai_support.a" "$out/support.o" "$out/strings.o" "$out/files.o" "$out/allocator.o" "$out/environment.o" "$out/printf.o" "$out/format.o" "$out/trunctfdf2.o" "$out/ashlti3.o" "$out/lshrti3.o" "$out/multi3.o"
mkdir -p "$out/licenses"
cp .ci-deps/printf/LICENSE "$out/licenses/printf-LICENSE"
curl --fail --location --retry 3 --silent --show-error \
    "https://raw.githubusercontent.com/llvm/llvm-project/$llvm_ref/compiler-rt/LICENSE.TXT" -o "$out/licenses/compiler-rt-LICENSE.TXT"
"$cc" "${flags[@]}" -Iexamples/rmlui-jai/shim -c ci/wasm/abi_layout.c -o "$out/abi.o"
"$ar" rcs "$out/lib/libjai_abi.a" "$out/abi.o"
# Native WebAssembly exception-based setjmp/longjmp, needed by FreeType.
sjlj_flags=(-mexception-handling -mllvm -wasm-enable-sjlj)
"$cc" "${flags[@]}" "${sjlj_flags[@]}" -c ci/wasm/freestanding/sjlj.c -o "$out/sjlj.o"
"$cc" "${flags[@]}" "${sjlj_flags[@]}" -c ci/wasm/sjlj_test.c -o "$out/sjlj_test.o"
"$ar" rcs "$out/lib/libjai_sjlj.a" "$out/sjlj.o" "$out/sjlj_test.o"
cmake -S ci/wasm/freetype -B .ci-build/freetype -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$root/ci/wasm/wasm64-toolchain.cmake" -DCMAKE_BUILD_TYPE=Release
cmake --build .ci-build/freetype --parallel 2
cp .ci-build/freetype/freetype/libfreetype.a "$out/lib/libfreetype.a"
"$cc" "${flags[@]}" "${sjlj_flags[@]}" -I.ci-build/freetype/freetype/include -I.ci-deps/freetype/include \
    -c ci/wasm/freetype_test.c -o "$out/freetype_test.o"
"$ar" rcs "$out/lib/libjai_freetype_test.a" "$out/freetype_test.o"
mkdir -p "$out/assets"
cp .ci-deps/RmlUi/Samples/assets/LatoLatin-Regular.ttf "$out/assets/"
cp .ci-deps/RmlUi/Samples/assets/LICENSE.txt "$out/licenses/RmlUi-assets-LICENSE.txt"
"$nm" --undefined-only "$out/lib/libfreetype.a" > "$out/freetype-undefined-symbols.txt"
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
FreeType: archive compilation only; full runtime integration NOT yet certified.
RmlUi and C++ runtime: NOT BUILT by this intermediate build.
Do not interpret successful archive compilation as an end-to-end Jai test.
STATUS
