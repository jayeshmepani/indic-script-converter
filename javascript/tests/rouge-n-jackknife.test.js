import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { rougeNJackknifeRecall } from '../src/index.js';

test('jackknife ROUGE-N uses shared vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./rouge-n-jackknife.json', import.meta.url), 'utf8'),
    );
    for (const item of cases) {
        assert.deepEqual(
            rougeNJackknifeRecall(item.candidate, item.references, item.n),
            item.result,
        );
    }
    assert.throws(() => rougeNJackknifeRecall([], [], 0));
    assert.throws(() => rougeNJackknifeRecall([], new Array(1), 1));
});
