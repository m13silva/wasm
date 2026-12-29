import assert from 'node:assert/strict';
import { readFile, writeFile } from 'node:fs/promises';

const binary = await readFile(new URL('./out/jai.wasm', import.meta.url));
const compiled = await WebAssembly.compile(binary);
let memory;
let reported = false;
let output = '';
const imports = {
    jai_host_putchar(character) {
        process.stdout.write(Buffer.from([character & 255]));
    },
    report_result(result, pointerBytes) {
        assert.equal(result, 0, 'Box2D simulation, cleanup and Jai allocation must pass');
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
await writeFile(new URL('./out/test.ok', import.meta.url), 'PASS: Jai + generated Box2D binding + Walloc, no Emscripten\n');
console.log(output.trim());
console.log('PASS: direct Jai WASM64, Box2D binding, Walloc, three simulations, zero outstanding Box2D bytes');
