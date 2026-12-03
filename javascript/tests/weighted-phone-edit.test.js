import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { weightedPhoneEditDistance as f } from '../src/index.js';

test('weighted phone edit uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./weighted-phone-edit.json', import.meta.url)));
    for (const c of cases) {
        const r = f(c.source, c.target, c.ins, c.del, c.subs, c.threshold);
        assert.equal(r.cost, c.cost, c.name);
        assert.equal(r.normalizedCost, c.normalized, c.name);
        assert.equal(r.withinThreshold, c.within, c.name);
        assert.deepEqual(r.trace, c.trace, c.name);
    }
    for (const args of [
        [[''], [], 1, 1, [], 0],
        [[], [], -1, 1, [], 0],
        [[], [], 1, 1, [['a', 'a', 0]], 0],
        [
            [],
            [],
            1,
            1,
            [
                ['a', 'b', 1],
                ['a', 'b', 2],
            ],
            0,
        ],
    ]) {
        assert.throws(() => f(...args));
    }
});
