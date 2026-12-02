import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { precisionAtK } from '../src/index.js';

test('precision at k uses shared vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./precision-at-k.json', import.meta.url), 'utf8'),
    );
    for (const item of cases) {
        const result = precisionAtK(item.judgments, item.k);
        for (const key of [
            'kind',
            'value',
            'reason',
            'numerator',
            'denominator',
            'retrievedCount',
            'judgedCount',
        ]) {
            assert.equal(result[key], item[key]);
        }
        assert.equal(result.unit, 'ranked item');
    }
    for (const k of [0, -1, true, 9007199254740992]) {
        assert.throws(() => precisionAtK([true], k), RangeError);
    }
    assert.throws(() => precisionAtK([1], 1), TypeError);
    assert.throws(() => precisionAtK(new Array(1), 1), TypeError);
});
