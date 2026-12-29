import assert from 'node:assert/strict';
import test from 'node:test';
import { createAssetFilesystem } from './asset-filesystem.mjs';

test('read-only asset filesystem: read, seek, EOF, errors, output and close', () => {
    const memory = new WebAssembly.Memory({ initial: 1 });
    const bytes = new Uint8Array(memory.buffer);
    bytes.set(new TextEncoder().encode('/test\0'), 16);
    const output = [];
    const fs = createAssetFilesystem(new Map([['/test', Buffer.from('abcde')]]), () => memory,
        (handle, data) => output.push([handle, data.toString()]));
    const io = fs.imports;
    const handle = io.jai_host_file_open(16n);
    assert.ok(handle >= 3);
    assert.equal(fs.openCount, 1);
    assert.equal(io.jai_host_file_read(handle, 100n, 3n), 3n);
    assert.equal(Buffer.from(bytes.subarray(100, 103)).toString(), 'abc');
    assert.equal(io.jai_host_file_tell(handle), 3n);
    assert.equal(io.jai_host_file_seek(handle, -1n, 2), 0);
    assert.equal(io.jai_host_file_read(handle, 100n, 8n), 1n);
    assert.equal(bytes[100], 'e'.charCodeAt(0));
    assert.equal(io.jai_host_file_read(handle, 100n, 8n), 0n);
    assert.equal(io.jai_host_file_seek(handle, 20n, 0), 0);
    assert.equal(io.jai_host_file_read(handle, 100n, 8n), 0n);
    assert.equal(io.jai_host_file_seek(handle, -1n, 0), -1);
    assert.equal(io.jai_host_file_write(handle, 100n, 1n), -1n);
    assert.equal(io.jai_host_file_write(2, 100n, 1n), 1n);
    assert.deepEqual(output, [[2, 'e']]);
    assert.throws(() => io.jai_host_file_read(handle, 65535n, 2n), RangeError);
    assert.equal(io.jai_host_file_close(handle), 0);
    assert.equal(io.jai_host_file_close(handle), -1);
    assert.equal(io.jai_host_file_tell(handle), -1n);
    assert.equal(io.jai_host_file_read(handle, 100n, 1n), -1n);
    assert.equal(fs.openCount, 0);
    bytes[16] = '!'.charCodeAt(0);
    assert.equal(io.jai_host_file_open(16n), -1);
});
