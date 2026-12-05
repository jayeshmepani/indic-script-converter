import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { surprisalPerplexity } from '../src/index.js';
test('surprisal and perplexity shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./surprisal-perplexity.json', import.meta.url)));
    for (const c of cases) {
        const r = surprisalPerplexity(c.p);
        for (let i = 0; i < c.s.length; i++) {
            if (c.s[i] === null) assert.equal(r.surprisalBits[i], null);
            else assert.ok(Math.abs(r.surprisalBits[i] - c.s[i]) < 1e-12);
        }
        if (c.value === null) {
            assert.equal(r.value, null);
            assert.equal(r.reason, c.reason);
        } else {
            assert.ok(Math.abs(r.value / c.value - 1) < 1e-12);
        }
    }
    for (const x of [[-1], [1.1], [true], [NaN], [Infinity]]) {
        assert.throws(() => surprisalPerplexity(x));
    }
    assert.throws(() => surprisalPerplexity(new Array(1)));
});
