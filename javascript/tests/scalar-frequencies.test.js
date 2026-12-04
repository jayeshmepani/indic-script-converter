import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { inspectScalarFrequencies } from '../src/index.js';
test('original scalar frequencies shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./scalar-frequencies.json', import.meta.url)));
    for (const c of cases) {
        const r = inspectScalarFrequencies(c.text);
        assert.equal(r.original, c.text);
        assert.equal(r.status, 'observed');
        assert.deepEqual(r.frequencies, c.frequencies);
        assert.equal(
            r.scalarCount,
            c.frequencies.reduce((n, x) => n + x.count, 0),
        );
    }
    assert.equal(inspectScalarFrequencies('\ud800').status, 'unavailable');
    assert.equal(inspectScalarFrequencies('\ud800').frequencies, null);
    assert.throws(() => inspectScalarFrequencies(null));
});
