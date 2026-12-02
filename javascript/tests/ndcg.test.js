import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { ndcgAtK } from '../src/index.js';

test('NDCG shared examples', () => {
    const cases = JSON.parse(readFileSync(new URL('./ndcg.json', import.meta.url)));
    for (const item of cases) {
        const result = ndcgAtK(item.judgments, item.k);
        assert.equal(result.kind, item.kind);
        assert.equal(result.reason, item.reason);
        for (const key of ['dcg', 'idealDcg', 'value']) {
            if (item[key] === null) {
                assert.equal(result[key], null);
            } else {
                assert.ok(
                    Math.abs(result[key] - item[key]) <= 1e-14 * Math.max(1, Math.abs(item[key])),
                );
            }
        }
    }
    for (const x of [-1, 53, 1.5, true]) assert.throws(() => ndcgAtK([x], 1), TypeError);
    assert.throws(() => ndcgAtK([1], 0), RangeError);
});
