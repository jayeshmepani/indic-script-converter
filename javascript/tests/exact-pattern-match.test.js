import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { exactPatternMatch } from '../src/index.js';

test('exact pattern matching uses shared vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./exact-pattern-match.json', import.meta.url), 'utf8'),
    );
    for (const item of cases) {
        assert.deepEqual(exactPatternMatch(item.reference, item.predicted), item.result);
    }
    assert.throws(() => exactPatternMatch(['a'], []));
    assert.throws(() => exactPatternMatch([1], ['1']));
    assert.throws(() => exactPatternMatch(new Array(1), ['a']));
});
