import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { multiclassConfusionMetrics } from '../src/index.js';
test('multiclass confusion shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./multiclass-confusion.json', import.meta.url)));
    for (const c of cases) {
        const r = multiclassConfusionMetrics(c.matrix);
        assert.equal(r.totalCount, c.total);
        assert.equal(r.correctCount, c.correct);
        assert.equal(r.classes.length, c.classes.length);
        for (let i = 0; i < c.classes.length; i++) {
            for (const key of Object.keys(c.classes[i])) {
                const v = c.classes[i][key];
                if (v === null) assert.equal(r.classes[i][key], null);
                else assert.ok(Math.abs(r.classes[i][key] - v) < 1e-12);
            }
        }
        for (const key of ['micro', 'macro']) {
            const v = c[key];
            if (v === null) assert.equal(r[`${key}F1`].value, null);
            else assert.ok(Math.abs(r[`${key}F1`].value - v) < 1e-12);
        }
    }
    for (const bad of [[[1, 2]], [[-1]], [[true]], [[Number.MAX_SAFE_INTEGER + 1]]]) {
        assert.throws(() => multiclassConfusionMetrics(bad));
    }
});
