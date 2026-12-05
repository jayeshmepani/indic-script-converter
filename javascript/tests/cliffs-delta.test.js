import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cliffsDelta } from '../src/index.js';

test('Cliff delta shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./cliffs-delta.json', import.meta.url), 'utf8'));
    for (const c of cases) {
        const r = cliffsDelta(c.first, c.second);
        for (const [key, value] of Object.entries(c)) {
            if (key !== 'first' && key !== 'second') assert.equal(r[key], value);
        }
    }
    for (const bad of [[true], [1.5], [9007199254740992], new Array(1)]) {
        assert.throws(() => cliffsDelta(bad, []));
    }
});
