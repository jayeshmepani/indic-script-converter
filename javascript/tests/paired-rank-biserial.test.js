import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { pairedRankBiserial } from '../src/index.js';

test('paired rank-biserial shared cases', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./paired-rank-biserial.json', import.meta.url), 'utf8'),
    );
    for (const c of cases) {
        const r = pairedRankBiserial(c.differences);
        for (const [key, value] of Object.entries(c)) {
            if (key !== 'differences') assert.equal(r[key], value);
        }
    }
    for (const bad of [[true], [1.5], [9007199254740992], new Array(1)]) {
        assert.throws(() => pairedRankBiserial(bad));
    }
});
