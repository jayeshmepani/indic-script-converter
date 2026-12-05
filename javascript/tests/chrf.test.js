import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { chrf } from '../src/index.js';

test('single-reference chrF shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./chrf.json', import.meta.url), 'utf8'));
    for (const c of cases) {
        const r = chrf(c.candidate, c.reference, c.maxOrder, c.beta);
        assert.equal(r.kind, c.kind, c.name);
        for (const key of ['value', 'meanPrecision', 'meanRecall']) {
            if (c[key] === null) assert.equal(r[key], null);
            else assert.ok(Math.abs(r[key] - c[key]) < 1e-14, c.name);
        }
        assert.deepEqual(r.orders?.map((x) => x.overlap) ?? null, c.overlaps);
    }
    for (const beta of [0, -1, true, Infinity, NaN]) assert.throws(() => chrf([], [], 1, beta));
    assert.throws(() => chrf([], [], 0));
    assert.throws(() => chrf([1], [], 1));
});
