import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { rougeNScores } from '../src/index.js';

test('ROUGE-N scores use shared vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./rouge-n-scores.json', import.meta.url), 'utf8'),
    );
    for (const item of cases) {
        assert.deepEqual(rougeNScores(item.candidate, item.reference, item.n), item.result);
    }
    assert.throws(() => rougeNScores([], [], 0));
    assert.throws(() => rougeNScores(new Array(1), [], 1));
});
