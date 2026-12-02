import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { lengthDispersion } from '../src/index.js';

test('length dispersion uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./dispersion.json', import.meta.url), 'utf8'));
    for (const item of cases) {
        const result = lengthDispersion(item.lengths);
        assert.equal(result.kind, item.kind);
        assert.equal(result.count, item.lengths.length);
        for (const key of [
            'mean',
            'median',
            'variance',
            'standardDeviation',
            'coefficientOfVariation',
            'histogramEntropyBits',
            'cvReason',
        ]) {
            if (typeof item[key] === 'number') assert.ok(Math.abs(result[key] - item[key]) < 1e-14);
            else assert.equal(result[key], item[key]);
        }
    }
    for (const bad of [-1, 1.5, true, 9007199254740992]) {
        assert.throws(() => lengthDispersion([bad]));
    }
    assert.throws(() => lengthDispersion(new Array(1)));
});
