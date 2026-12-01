import assert from 'node:assert/strict';
import test from 'node:test';
import { notApplicable, not_applicable, observed, uncertain, unavailable } from '../src/index.js';

test('four-way result semantics preserves valid falsy observations', () => {
    for (const value of [0, false, '']) {
        assert.deepEqual(observed(value), { kind: 'observed', value, reason: null });
    }
    assert.throws(() => observed(null), TypeError);
    assert.throws(() => observed(undefined), TypeError);
    for (const [fn, kind] of [
        [notApplicable, 'N/A'],
        [not_applicable, 'N/A'],
        [unavailable, 'unavailable'],
        [uncertain, 'uncertain'],
    ]) {
        assert.deepEqual(fn(), { kind, value: null, reason: null });
        assert.deepEqual(fn('needs evidence'), { kind, value: null, reason: 'needs evidence' });
        assert.throws(() => fn(2), TypeError);
    }
});
