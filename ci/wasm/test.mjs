import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const entry = pathToFileURL(resolve(process.argv[2] ?? 'out/wasm64/smoke.mjs'));
const wasmBinary = await readFile(new URL('./smoke.wasm', entry));
const { default: createModule } = await import(entry.href);
const module = await createModule({ wasmBinary });
assert.equal(module._smoke_pointer_size(), 8, 'This must be a real WASM64 build');
const address = module._smoke_address();
assert.equal(typeof address, 'bigint', 'uint64_t must cross the JS boundary as BigInt');
assert.ok(address > 0n);
assert.equal(module._smoke_box2d(), 0, 'Box2D must simulate a falling dynamic body');
assert.equal(module._smoke_freetype(), 0, 'FreeType must initialize and report its version');
assert.equal(module._smoke_rmlui(), 0, 'RmlUi must load RML, lay it out, and produce geometry through the C shim');
assert.equal(module._smoke_rmlui(), 0, 'RmlUi must support a second initialization/shutdown cycle');
console.log('PASS: WASM64 ABI, Box2D simulation, FreeType, RmlUi document layout/render and C shim');
