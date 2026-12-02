import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { ngramStatistics } from '../src/index.js';

test('n-gram statistics use shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./ngrams.json', import.meta.url), 'utf8'));
    for (const item of cases) {
        const result = ngramStatistics(item.units, item.n);
        for (const key of ['n', 'total', 'unique', 'kind', 'distinctN', 'repeatRate']) {
            assert.equal(result[key], item[key]);
        }
        assert.equal(result.reason, item.total ? null : 'No n-grams available');
        assert.equal(result.unit, 'caller-supplied string');
    }
    for (const n of [0, -1, true, 9007199254740992]) {
        assert.throws(() => ngramStatistics(['a'], n), RangeError);
    }
    assert.throws(() => ngramStatistics(['a', 1], 1), TypeError);
    assert.throws(() => ngramStatistics(new Array(1), 1), TypeError);
});
