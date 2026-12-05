import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { burrowsDelta } from '../src/index.js';
test('Burrows delta shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./burrows-delta.json', import.meta.url)));
    for (const c of cases) {
        const r = burrowsDelta(c.left, c.right);
        if (c.value === null) {
            assert.equal(r.value, null);
            assert.equal(r.reason, c.reason);
        } else if (c.value === 0 || c.value < 1e-300) {
            assert.equal(r.value, c.value);
        } else {
            assert.ok(Math.abs(r.value / c.value - 1) < 1e-12);
        }
    }
    for (const [a, b] of [
        [[1], []],
        [[true], [1]],
        [[Infinity], [1]],
    ]) {
        assert.throws(() => burrowsDelta(a, b));
    }
});
