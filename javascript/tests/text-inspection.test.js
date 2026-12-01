import assert from 'node:assert/strict';
import test from 'node:test';
import { inspectUnicodeScalars } from '../src/index.js';

test('inspects original Unicode scalar values without normalization', () => {
    assert.deepEqual(inspectUnicodeScalars('कि𑬀'), {
        original: 'कि𑬀',
        scalarCount: 3,
        scalars: [0x915, 0x93f, 0x11b00],
    });
    assert.deepEqual(inspectUnicodeScalars(''), { original: '', scalarCount: 0, scalars: [] });
    assert.deepEqual(
        inspectUnicodeScalars('a\u0304॑\u{E0001}').scalars,
        [0x61, 0x304, 0x951, 0xe0001],
    );
    assert.throws(() => inspectUnicodeScalars('\ud800'), RangeError);
    assert.throws(() => inspectUnicodeScalars('\udfff'), RangeError);
});
