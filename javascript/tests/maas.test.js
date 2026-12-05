import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { maasASquared } from '../src/index.js';

test('Maas a² shared examples', () => {
    const cases = JSON.parse(readFileSync(new URL('./maas.json', import.meta.url)));
    for (const item of cases) {
        const actual = maasASquared(item.tokens);
        assert.equal(actual.tokenCount, item.n);
        assert.equal(actual.typeCount, item.v);
        assert.equal(actual.kind, item.expected === null ? 'unavailable' : 'observed');
        if (item.expected === null) assert.equal(actual.value, null);
        else assert.ok(Math.abs(actual.value - item.expected) < 1e-14);
    }
    assert.throws(() => maasASquared(['a', 2]), TypeError);
});
