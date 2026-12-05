import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { rougeN } from '../src/index.js';

test('ROUGE-N uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./rouge-n.json', import.meta.url), 'utf8'));
    for (const item of cases) {
        assert.deepEqual(rougeN(item.candidate, item.reference, item.n), item.result);
    }
    assert.throws(() => rougeN([], [], 0));
    assert.throws(() => rougeN(new Array(1), [], 1));
});
