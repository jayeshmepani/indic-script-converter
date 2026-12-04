import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { corpusBleu } from '../src/index.js';

test('corpus BLEU shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./corpus-bleu.json', import.meta.url), 'utf8'));
    for (const c of cases) {
        const r = corpusBleu(c.candidates, c.references, c.maxOrder);
        for (const k of ['kind', 'candidateLength', 'referenceLength']) {
            assert.equal(r[k], c[k], c.name);
        }
        for (const k of ['value', 'brevityPenalty']) {
            if (c[k] === null) assert.equal(r[k], null);
            else assert.ok(Math.abs(r[k] - c[k]) < 1e-14, c.name);
        }
        assert.deepEqual(r.orders?.map((x) => x.numerator) ?? null, c.numerators);
        assert.deepEqual(r.orders?.map((x) => x.denominator) ?? null, c.denominators);
    }
    assert.throws(() => corpusBleu([['a']], [[]], 1));
    assert.throws(() => corpusBleu([], [], 0));
});
