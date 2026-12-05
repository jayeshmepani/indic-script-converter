import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { exactPairedSignFlip } from '../src/index.js';

test('exact paired sign flips use shared cases', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./paired-sign-flip.json', import.meta.url), 'utf8'),
    );
    for (const c of cases) {
        const r = exactPairedSignFlip(c.differences);
        for (const key of ['kind', 'observedSum', 'extremeCount', 'assignmentCount', 'value']) {
            assert.equal(r[key], c[key]);
        }
    }
    for (const bad of [
        [true],
        [1.5],
        [9007199254740992],
        [9007199254740991, 1],
        Array(21).fill(0),
        new Array(1),
    ]) {
        assert.throws(() => exactPairedSignFlip(bad));
    }
});

test('directional exact sign flips use shared cases', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./paired-sign-flip-alternatives.json', import.meta.url), 'utf8'),
    );
    for (const c of cases) {
        const r = exactPairedSignFlip(c.differences, c.inputAlternative);
        for (const key of [
            'kind',
            'alternative',
            'observedSum',
            'extremeCount',
            'assignmentCount',
            'value',
        ]) {
            assert.equal(r[key], c[key]);
        }
    }
    for (const bad of ['invalid', '', null]) assert.throws(() => exactPairedSignFlip([], bad));
});
