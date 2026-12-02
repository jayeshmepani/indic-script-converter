import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { ngramNovelty } from '../src/index.js';

test('n-gram novelty uses shared vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./ngram-novelty.json', import.meta.url), 'utf8'),
    );
    for (const item of cases) {
        const result = ngramNovelty(item.generated, item.reference, item.n);
        for (const key of [
            'n',
            'kind',
            'numerator',
            'denominator',
            'referenceNgramCount',
            'value',
            'reason',
        ]) {
            assert.equal(result[key], item[key]);
        }
        assert.equal(result.unit, 'caller-supplied string');
    }
    for (const n of [0, -1, true, 9007199254740992]) {
        assert.throws(() => ngramNovelty(['a'], ['a'], n), RangeError);
    }
    assert.throws(() => ngramNovelty(['a'], [1], 1), TypeError);
    assert.throws(() => ngramNovelty(['a'], new Array(1), 1), TypeError);
});
