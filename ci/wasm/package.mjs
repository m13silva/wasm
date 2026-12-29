import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { cp, mkdir, readFile, readdir, stat, writeFile } from 'node:fs/promises';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const build = resolve(process.argv[2] ?? 'out/wasm64');
const deps = resolve(process.argv[3] ?? '.ci-deps');
const destination = resolve(process.argv[4] ?? 'dist/wasm64');
const workspace = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const artifacts = JSON.parse(await readFile(join(build, 'artifacts.json'), 'utf8'));
const required = ['libbox2d.a', 'librmlui.a', 'libfreetype.a', 'librmlui_shim.a'];
for (const name of required) {
    if (typeof artifacts[name] !== 'string' || !(await stat(artifacts[name])).isFile()) {
        throw new Error(`Missing compiled library: ${name}`);
    }
}

const repositories = {};
for (const [name, environment] of [['box2d', 'BOX2D_COMMIT'], ['RmlUi', 'RMLUI_COMMIT'], ['freetype', 'FREETYPE_COMMIT'], ['emsdk', null]]) {
    const result = spawnSync('git', ['-C', join(deps, name), 'rev-parse', 'HEAD'], { encoding: 'utf8' });
    if (result.error || result.status !== 0) throw new Error(`Cannot identify ${name}: ${result.error ?? result.stderr}`);
    const commit = result.stdout.trim();
    if (!/^[0-9a-f]{40}$/.test(commit)) throw new Error(`Invalid commit for ${name}`);
    if (environment && process.env[environment] && process.env[environment] !== commit) {
        throw new Error(`${name} does not match ${environment}`);
    }
    repositories[name] = commit;
}

await mkdir(dirname(destination), { recursive: true });
// Refuse stale bundles; never recursively delete a caller-provided directory.
await mkdir(destination);
async function copy(source, target) {
    await mkdir(dirname(join(destination, target)), { recursive: true });
    await cp(source, join(destination, target), { recursive: true, errorOnExist: true, force: false });
}
for (const name of required) await copy(artifacts[name], `lib/${name}`);
await copy(join(deps, 'box2d/include/box2d'), 'include/box2d');
await copy(join(deps, 'RmlUi/Include/RmlUi'), 'include/RmlUi');
await copy(join(deps, 'freetype/include'), 'include/freetype2');
// CMake-generated FreeType configuration must replace the template headers.
await cp(join(build, 'freetype/include/freetype/config'), join(destination, 'include/freetype2/freetype/config'), { recursive: true });
await copy(join(workspace, 'examples/rmlui-jai/shim/rmlui_shim.h'), 'include/rmlui_shim.h');
await copy(join(build, 'smoke.mjs'), 'tests/smoke.mjs');
await copy(join(build, 'smoke.wasm'), 'tests/smoke.wasm');
await copy(join(workspace, 'ci/wasm/test.mjs'), 'tests/test.mjs');
await copy(join(workspace, 'ci/wasm/ARTIFACTS.md'), 'README.md');

// Include the actual Emscripten C/C++ headers and generated wasm64 runtime
// libraries, not the incompatible wasm32 sysroot or the full compiler SDK.
const sysroot = join(deps, 'emsdk/upstream/emscripten/cache/sysroot');
await copy(join(sysroot, 'include'), 'runtime/include');
await copy(join(sysroot, 'lib/wasm64-emscripten'), 'runtime/lib/wasm64-emscripten');
await copy(join(deps, 'box2d/LICENSE'), 'licenses/box2d-LICENSE');
await copy(join(deps, 'RmlUi/LICENSE.txt'), 'licenses/RmlUi-LICENSE.txt');
await copy(join(deps, 'freetype/docs'), 'licenses/freetype');
await copy(join(deps, 'emsdk/upstream/emscripten/LICENSE'), 'licenses/emscripten-LICENSE');
await copy(join(deps, 'emsdk/upstream/emscripten/AUTHORS'), 'licenses/emscripten-AUTHORS');
for (const file of [
    'system/include/SDL/COPYING',
    'system/lib/compiler-rt/LICENSE.TXT',
    'system/lib/libc/musl/COPYRIGHT',
    'system/lib/libcxx/LICENSE.TXT',
    'system/lib/libcxxabi/LICENSE.TXT',
    'system/lib/libunwind/LICENSE.TXT',
    'system/lib/llvm-libc/LICENSE.TXT',
    'system/lib/mimalloc/LICENSE',
    'system/lib/openmp/LICENSE.TXT',
    'system/lib/openmp/src/thirdparty/ittnotify/LICENSE.txt',
]) {
    await copy(join(deps, 'emsdk/upstream/emscripten', file), `licenses/emscripten/${file}`);
}

await writeFile(join(destination, 'manifest.json'), `${JSON.stringify({
    target: 'wasm64-unknown-emscripten',
    pointer_bits: 64,
    emscripten: process.env.EMSCRIPTEN_VERSION ?? 'unknown',
    profile: 'Release',
    simd: false,
    pthreads: false,
    exceptions: false,
    rtti: false,
    repositories,
    libraries: required,
    c_flags: ['-sMEMORY64=1'],
    cxx_flags: ['-sMEMORY64=1', '-fno-exceptions', '-fno-rtti'],
    definitions: ['RMLUI_STATIC_LIB', 'BOX2D_DISABLE_SIMD'],
    smoke_test: 'node tests/test.mjs tests/smoke.mjs',
    jai_link_tested: false,
}, null, 2)}\n`);

async function checksums(directory) {
    const lines = [];
    for (const entry of (await readdir(directory, { withFileTypes: true })).sort((a, b) => a.name.localeCompare(b.name, 'en'))) {
        const path = join(directory, entry.name);
        if (entry.isDirectory()) lines.push(...await checksums(path));
        else if (entry.isFile()) {
            const hash = createHash('sha256').update(await readFile(path)).digest('hex');
            lines.push(`${hash}  ${relative(destination, path).replaceAll('\\', '/')}`);
        } else throw new Error(`Unexpected non-file artifact: ${path}`);
    }
    return lines;
}
await writeFile(join(destination, 'SHA256SUMS'), `${(await checksums(destination)).join('\n')}\n`);
console.log(`Packaged WASM64 libraries and runtime: ${destination}`);
