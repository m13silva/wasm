import assert from 'node:assert/strict';
import { readFile, writeFile, rm } from 'node:fs/promises';
import { createAssetFilesystem } from './asset-filesystem.mjs';

// A failed rerun must not leave a success marker from an older executable.
await rm(new URL('./out/test.ok', import.meta.url), { force: true });
const binary = await readFile(new URL('./out/jai.wasm', import.meta.url));
const compiled = await WebAssembly.compile(binary);
let memory;
let reported = false;
let output = '';
const assets = new Map([
    ['/assets/LatoLatin-Regular.ttf', await readFile(new URL('./inputs/assets/LatoLatin-Regular.ttf', import.meta.url))],
]);
const filesystem = createAssetFilesystem(assets, () => memory);
const imports = {
    ...filesystem.imports,
    jai_host_putchar(character) {
        process.stdout.write(Buffer.from([character & 255]));
    },
    report_result(result, pointerBytes) {
        assert.equal(result, 0, 'SjLj, FreeType, Box2D, cleanup and Jai allocation must pass');
        assert.equal(pointerBytes, 8);
        reported = true;
    },
    wasm_write_string(count, data) {
        output += new TextDecoder().decode(new Uint8Array(memory.buffer, Number(data), Number(count)));
        return 0;
    },
    wasm_debug_break() { throw new Error('Jai debug break'); },
};
// No Proxy/no-op fallback: an unsupported libc, WASI or Emscripten import fails.
for (const entry of WebAssembly.Module.imports(compiled)) {
    assert.equal(entry.module, 'env', `Unexpected runtime namespace: ${entry.module}`);
    assert.equal(entry.kind, 'function');
    assert.equal(typeof imports[entry.name], 'function', `Unsupported import: ${entry.name}`);
}
const instance = await WebAssembly.instantiate(compiled, { env: imports });
memory = instance.exports.memory;
instance.exports.main(0, 0n);
assert.ok(reported, 'Jai must complete and report its result');
assert.match(output, /BOX2D_JAI_WASM64 result=0/);
assert.match(output, /WASM64 native setjmp\/longjmp result=0/);
assert.match(output, /FREETYPE_JAI_WASM64 result=0/);
assert.equal((output.match(/FREETYPE_JAI_WASM64 result=0/g) ?? []).length, 3);
assert.equal(filesystem.openCount, 0, 'FreeType must close every asset file');
await writeFile(new URL('./out/test.ok', import.meta.url), 'PASS: Jai + Box2D binding + Walloc + native SjLj + FreeType rasterization, no Emscripten\n');
console.log(output.trim());
console.log('PASS: direct Jai WASM64, Box2D binding, Walloc, three simulations, zero outstanding Box2D bytes');
console.log('PASS: native WASM SjLj, FreeType font loading/rasterization, zero outstanding FreeType bytes and asset handles');
