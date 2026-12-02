import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { candidateDecision } from '../src/index.js';

test('candidate decisions use shared vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./candidate-decision.json', import.meta.url), 'utf8'),
    );
    for (const item of cases) assert.deepEqual(candidateDecision(item.costs), item.result);
    for (const bad of [-0.1, NaN, Infinity, true, null]) {
        assert.throws(() => candidateDecision([bad]));
    }
    assert.throws(() => candidateDecision(new Array(1)));
});
