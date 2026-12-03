import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spearmanExactDecimals, kendallExactDecimals } from '../src/index.js';

test('exact decimal ranks use shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./exact-decimal-ranks.json', import.meta.url)));
    for (const c of cases) {
        for (const [fn, key] of [
            [spearmanExactDecimals, 'spearman'],
            [kendallExactDecimals, 'kendall'],
        ]) {
            const value = fn(c.x, c.y).value;
            if (c[key] === null) assert.equal(value, null);
            else assert.ok(Math.abs(value - c[key]) < 1e-14, c.name);
        }
    }
    for (const v of ['01', '+1', '.1', '1.', '1e2', '1\n', '', 1]) {
        assert.throws(() => spearmanExactDecimals([v], ['1']));
    }
});
