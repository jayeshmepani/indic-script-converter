import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { selfBleu } from '../src/index.js';

test('Self-BLEU shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./self-bleu.json', import.meta.url), 'utf8'));
    for (const c of cases) {
        const r = selfBleu(c.segments, c.maxOrder);
        assert.equal(r.kind, c.kind, c.name);
        assert.equal(r.evaluatedCount, c.evaluatedCount);
        if (c.value === null) assert.equal(r.value, null);
        else assert.ok(Math.abs(r.value - c.value) < 1e-14, c.name);
        assert.equal(r.scores.length, c.individual.length);
        r.scores.forEach((x, i) => {
            if (c.individual[i] === null) assert.equal(x.value, null);
            else assert.ok(Math.abs(x.value - c.individual[i]) < 1e-14, c.name);
        });
    }
    assert.throws(() => selfBleu([], 0));
    assert.throws(() => selfBleu([[1]], 1));
});
