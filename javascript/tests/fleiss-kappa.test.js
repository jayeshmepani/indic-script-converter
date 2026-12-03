import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { fleissKappa } from '../src/index.js';

test('Fleiss kappa uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./fleiss-kappa.json', import.meta.url)));
    for (const item of cases) {
        const result = fleissKappa(item.counts);
        assert.equal(result.kind, item.kind, item.name);
        assert.equal(result.ratingsPerItem, item.ratings);
        for (const key of ['itemAgreements', 'categoryProportions']) {
            assert.equal(result[key].length, item[key].length);
            result[key].forEach((value, i) => assert.ok(Math.abs(value - item[key][i]) < 1e-14));
        }
        for (const [field, key] of [
            ['value', 'value'],
            ['observedAgreement', 'observed'],
            ['expectedAgreement', 'expected'],
        ]) {
            if (item[key] === null) assert.equal(result[field], null);
            else assert.ok(Math.abs(result[field] - item[key]) < 1e-14, item.name);
        }
    }
});

test('Fleiss rejects invalid counts', () => {
    for (const counts of [
        [[]],
        [[2], [1]],
        [[1, -1]],
        [[true, 1]],
        [[1.5, 1]],
        [[Number.MAX_SAFE_INTEGER, 1]],
        [new Array(2)],
    ]) {
        assert.throws(() => fleissKappa(counts));
    }
});
