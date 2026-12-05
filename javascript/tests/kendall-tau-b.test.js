import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { kendallTauB } from '../src/index.js';

test('Kendall tau-b uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./kendall-tau-b.json', import.meta.url)));
    for (const item of cases) {
        const result = kendallTauB(item.x, item.y);
        assert.deepEqual(
            ['concordant', 'discordant', 'tiesXOnly', 'tiesYOnly', 'tiesBoth'].map(
                (key) => result[key],
            ),
            item.counts,
        );
        assert.equal(result.excludedItems, item.excluded);
        assert.ok(result.value === null || (result.value >= -1 && result.value <= 1));
        if (item.value === null) assert.equal(result.value, null);
        else assert.ok(Math.abs(result.value - item.value) < 1e-14, item.name);
    }
});

test('Kendall rejects invalid observations', () => {
    for (const [x, y] of [
        [[1], []],
        [[null], [true]],
        [[Infinity], [1]],
        [new Array(1), [null]],
    ]) {
        assert.throws(() => kendallTauB(x, y));
    }
});
