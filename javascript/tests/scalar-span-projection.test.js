import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { projectScalarSpan } from '../src/index.js';

test('scalar span projection uses shared cases', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./scalar-span-projection.json', import.meta.url), 'utf8'),
    );
    for (const c of cases) {
        const r = projectScalarSpan(c.source, c.target, c.spans, c.start, c.end, c.direction);
        for (const key of ['kind', 'outputInterval', 'spanIndices', 'issue']) {
            assert.deepEqual(r[key], c[key], c.name);
        }
    }
    for (const [a, b] of [
        [0, 0],
        [-1, 1],
        [0, 2],
        [true, 1],
    ]) {
        assert.throws(() => projectScalarSpan('a', 'x', [[0, 1, 0, 1]], a, b));
    }
    assert.throws(() => projectScalarSpan('a', 'x', [[0, 1, 0, 1]], 0, 1, 'bad'));
    const r = projectScalarSpan('\ud800', 'x', [], 0, 1);
    assert.equal(r.kind, 'unavailable');
    assert.equal(r.issue.code, 'invalid-scalar-input');
});
