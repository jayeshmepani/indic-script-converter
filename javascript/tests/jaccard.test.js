import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { jaccardSimilarity } from '../src/index.js';

test('Jaccard shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./jaccard.json', import.meta.url), 'utf8'));
    for (const item of cases) {
        const result = jaccardSimilarity(item.left, item.right);
        for (const key of ['kind', 'value', 'numerator', 'denominator']) {
            assert.equal(result[key], item[key]);
        }
        assert.equal(result.reason, item.kind === 'unavailable' ? 'The union is empty' : null);
    }
    assert.throws(() => jaccardSimilarity(['x', 1], []), TypeError);
});
