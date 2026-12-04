import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { transitionEntropyFromStates } from '../src/index.js';
test('state transition entropy shared cases', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./state-transition-entropy.json', import.meta.url)),
    );
    for (const c of cases) {
        const r = transitionEntropyFromStates(c.units);
        assert.deepEqual(r.states, c.states);
        assert.deepEqual(r.edges, c.edges);
        if (c.value === null) assert.equal(r.value, null);
        else assert.ok(Math.abs(r.value - c.value) < 1e-12);
    }
    for (const bad of [[1], ['\ud800'], new Array(1)]) {
        assert.throws(() => transitionEntropyFromStates(bad));
    }
});
