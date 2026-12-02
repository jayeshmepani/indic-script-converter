import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { constraintSatisfaction } from '../src/index.js';

test('constraint satisfaction uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./constraints.json', import.meta.url), 'utf8'));
    for (const item of cases) {
        const result = constraintSatisfaction(item.passed, item.tested);
        for (const key of ['kind', 'value', 'reason', 'violations']) {
            assert.equal(result[key], item[key]);
        }
        assert.equal(result.numerator, item.passed);
        assert.equal(result.denominator, item.tested);
        assert.equal(result.unit, 'constraint');
    }
    for (const [passed, tested] of [
        [-1, 1],
        [1, 0],
        [0, -1],
        [true, 1],
        [0, 9007199254740992],
    ]) {
        assert.throws(() => constraintSatisfaction(passed, tested), RangeError);
    }
});
