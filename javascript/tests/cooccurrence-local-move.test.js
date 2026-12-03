import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cooccurrenceLocalMove } from '../src/index.js';

test('deterministic local move shared cases and invalid limits', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./cooccurrence-local-move.json', import.meta.url)),
    );
    for (const c of cases) {
        const r = cooccurrenceLocalMove(c.units, c.window, c.maxPasses);
        assert.deepEqual(r.partition, c.partition, c.name);
        assert.deepEqual(
            [r.passes, r.moveCount, r.converged],
            [c.passes, c.moves, c.converged],
            c.name,
        );
        for (const key of ['initialModularity', 'finalModularity']) {
            if (c[key] === null) assert.equal(r[key], null, c.name);
            else assert.ok(Math.abs(r[key] - c[key]) < 1e-12, c.name);
        }
        assert.equal(r.phase, 'local move only');
    }
    for (const limit of [0, -1, true, 1.5, 9007199254740992]) {
        assert.throws(() => cooccurrenceLocalMove([], 1, limit));
    }
});
