import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { constraintInformation } from '../src/index.js';
test('constraint information shared cases', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./constraint-information.json', import.meta.url)),
    );
    for (const c of cases) {
        const r = constraintInformation(c.valid, c.total);
        assert.equal(r.feasibility, c.feasibility);
        if (c.value === null) assert.equal(r.value, null);
        else if (c.value === 0) assert.equal(r.value, 0);
        else assert.ok(Math.abs(r.value / c.value - 1) < 1e-12);
    }
    for (const c of [
        [1, 0],
        [-1, 1],
        [true, 1],
        [1, Number.MAX_SAFE_INTEGER + 1],
    ]) {
        assert.throws(() => constraintInformation(...c));
    }
});
