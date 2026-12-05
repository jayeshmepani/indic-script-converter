import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spearmanExactIntegers, kendallExactIntegers } from '../src/index.js';

test('exact integer ranks use shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./exact-ranks.json', import.meta.url)));
    for (const item of cases) {
        for (const [fn, key] of [
            [spearmanExactIntegers, 'spearman'],
            [kendallExactIntegers, 'kendall'],
        ]) {
            const value = fn(item.x, item.y).value;
            if (item[key] === null) assert.equal(value, null);
            else assert.ok(Math.abs(value - item[key]) < 1e-14, item.name);
        }
    }
    for (const invalid of ['01', '-0', '+1', '1\n', '', 1]) {
        assert.throws(() => spearmanExactIntegers([invalid], ['1']));
    }
});
