import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { jensenShannonDivergence } from '../src/index.js';
test('Jensen–Shannon divergence shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./jensen-shannon.json', import.meta.url)));
    for (const c of cases) {
        const r = jensenShannonDivergence(c.p, c.q);
        assert.equal(r.kind, c.value === null ? 'unavailable' : 'observed');
        if (c.value === null) assert.equal(r.value, null);
        else assert.ok(Math.abs(r.value - c.value) < 1e-12);
    }
    for (const [p, q] of [
        [[1], [1, 2]],
        [[-1], [1]],
        [[true], [1]],
        [[Number.MAX_SAFE_INTEGER], [1]],
    ]) {
        assert.throws(() => jensenShannonDivergence(p, q));
    }
});
