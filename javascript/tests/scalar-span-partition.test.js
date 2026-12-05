import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { validateScalarSpanPartition } from '../src/index.js';

test('scalar span partitions use shared cases', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./scalar-span-partition.json', import.meta.url), 'utf8'),
    );
    for (const c of cases) {
        const r = validateScalarSpanPartition(c.source, c.target, c.spans);
        for (const key of ['kind', 'valid', 'sourceScalarCount', 'targetScalarCount', 'issue']) {
            assert.deepEqual(r[key], c[key], c.name);
        }
        assert.equal(r.source, c.source);
        assert.equal(r.target, c.target);
    }
    for (const bad of [
        [[0, 1, 0]],
        [[0, -1, 0, 1]],
        [[0, true, 0, 1]],
        [[0, 9007199254740992, 0, 1]],
        [new Array(4)],
    ]) {
        assert.throws(() => validateScalarSpanPartition('', '', bad));
    }
    const r = validateScalarSpanPartition('\ud800', 'a', []);
    assert.equal(r.kind, 'unavailable');
    assert.equal(r.valid, null);
});
