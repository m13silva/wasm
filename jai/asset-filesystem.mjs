// An explicit, read-only filesystem over supplied assets, not arbitrary disk
// access. Handles 0..2 are reserved for stdin/stdout/stderr.
export function createAssetFilesystem(assets, getMemory, write = (handle, bytes) => {
    (handle === 1 ? process.stdout : process.stderr).write(bytes);
}, environment = process.env) {
    const files = new Map();
    let nextHandle = 3;
    function range(pointer, count) {
        const start = Number(pointer), size = Number(count);
        const memory = getMemory().buffer;
        if (!Number.isSafeInteger(start) || !Number.isSafeInteger(size) || start < 0 || size < 0 || start > memory.byteLength - size)
            throw new RangeError('Asset I/O outside WASM memory');
        return new Uint8Array(memory, start, size);
    }
    function string(pointer) {
        const start = Number(pointer);
        const bytes = range(pointer, Math.min(4096, getMemory().buffer.byteLength - start));
        const end = bytes.indexOf(0);
        if (end < 0) throw new Error('Invalid or unterminated asset path');
        return new TextDecoder('utf-8', { fatal: true }).decode(bytes.subarray(0, end));
    }
    const imports = {
        jai_host_getenv(name, pointer, capacity) {
            const value = environment[string(name)];
            if (value === undefined) return -1n;
            const encoded = new TextEncoder().encode(value);
            if (BigInt(capacity) >= BigInt(encoded.length + 1)) {
                const target = range(pointer, encoded.length + 1);
                target.set(encoded);
                target[encoded.length] = 0;
            }
            return BigInt(encoded.length);
        },
        jai_host_file_open(pointer) {
            const data = assets.get(string(pointer));
            if (!data) return -1;
            const handle = nextHandle++;
            files.set(handle, { data, position: 0 });
            return handle;
        },
        jai_host_file_read(handle, pointer, count) {
            const file = files.get(handle);
            if (!file) return -1n;
            const target = range(pointer, count);
            const size = Math.min(target.length, Math.max(0, file.data.length - file.position));
            target.set(file.data.subarray(file.position, file.position + size));
            file.position += size;
            return BigInt(size);
        },
        jai_host_file_write(handle, pointer, count) {
            if (handle !== 1 && handle !== 2) return -1n;
            const bytes = Buffer.from(range(pointer, count));
            write(handle, bytes);
            return BigInt(bytes.length);
        },
        jai_host_file_seek(handle, offset, origin) {
            const file = files.get(handle);
            if (!file || ![0, 1, 2].includes(origin)) return -1;
            const base = origin === 0 ? 0 : origin === 1 ? file.position : file.data.length;
            const position = BigInt(base) + BigInt(offset);
            if (position < 0n || position > BigInt(Number.MAX_SAFE_INTEGER)) return -1;
            file.position = Number(position);
            return 0;
        },
        jai_host_file_tell(handle) {
            const file = files.get(handle);
            return file ? BigInt(file.position) : -1n;
        },
        jai_host_file_close(handle) {
            return files.delete(handle) ? 0 : -1;
        },
    };
    return { imports, get openCount() { return files.size; } };
}
