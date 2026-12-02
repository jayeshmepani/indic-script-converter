import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { rougeNPooledRecall } from '../src/index.js';

test('pooled-reference ROUGE-N uses shared vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./rouge-n-pooled.json', import.meta.url), 'utf8'),
    );
    for (const item of cases) {
        assert.deepEqual(rougeNPooledRecall(item.candidate, item.references, item.n), item.result);
    }
    assert.throws(() => rougeNPooledRecall([], [], 0));
    assert.throws(() => rougeNPooledRecall([], new Array(1), 1));
});
