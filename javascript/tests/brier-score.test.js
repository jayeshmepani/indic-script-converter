import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { brierScore } from '../src/index.js';

test('Brier score uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./brier-score.json', import.meta.url), 'utf8'));
    for (const item of cases) {
        const result = brierScore(item.expected, item.probabilities);
        for (const key of [
            'kind',
            'value',
            'reason',
            'numerator',
            'denominator',
            'totalItems',
            'excludedItems',
        ]) {
            assert.equal(result[key], item[key]);
        }
        assert.equal(result.unit, 'item');
    }
    for (const value of [-0.01, 1.01, NaN, Infinity, true]) {
        assert.throws(() => brierScore([true], [value]), RangeError);
    }
    assert.throws(() => brierScore([1], [0.5]), TypeError);
    assert.throws(() => brierScore([true], []), RangeError);
    assert.throws(() => brierScore([true], new Array(1)), RangeError);
});
