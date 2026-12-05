import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { honoreR } from '../src/index.js';

test('Honoré R shared examples', () => {
    const cases = JSON.parse(readFileSync(new URL('./honore.json', import.meta.url)));
    for (const item of cases) {
        const actual = honoreR(item.tokens);
        assert.equal(actual.tokenCount, item.n);
        assert.equal(actual.typeCount, item.v);
        assert.equal(actual.hapaxCount, item.v1);
        assert.equal(actual.kind, item.expected === null ? 'unavailable' : 'observed');
        if (item.expected === null) assert.equal(actual.value, null);
        else assert.ok(Math.abs(actual.value - item.expected) < 1e-12);
    }
    assert.throws(() => honoreR(['a', 2]), TypeError);
});
