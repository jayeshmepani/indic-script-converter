import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { pointwiseMutualInformation as pmi } from '../src/index.js';

test('PMI shared cases and invalid tables', () => {
    const cases = JSON.parse(readFileSync(new URL('./pmi.json', import.meta.url)));
    for (const c of cases) {
        const r = pmi(c.joint, c.x, c.y, c.total);
        if (c.value === null) assert.equal(r.value, null, c.name);
        else assert.ok(Math.abs(r.value - c.value) < 1e-12, c.name);
        assert.equal(r.jointCount, c.joint);
        assert.equal(r.smoothing, 'none');
    }
    for (const c of [
        [2, 1, 2, 3],
        [0, 8, 8, 10],
        [-1, 1, 1, 2],
        [0, 0, 0, 9007199254740992],
    ]) {
        assert.throws(() => pmi(...c));
    }
});
