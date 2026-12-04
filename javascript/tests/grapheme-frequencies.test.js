import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { inspectGraphemeFrequencies } from '../src/index.js';
test('original grapheme frequencies shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./grapheme-frequencies.json', import.meta.url)));
    for (const c of cases) {
        const r = inspectGraphemeFrequencies(c.text);
        assert.equal(r.original, c.text);
        assert.equal(r.status, 'observed');
        assert.deepEqual(r.frequencies, c.frequencies);
        assert.equal(
            r.graphemeCount,
            c.frequencies.reduce((n, x) => n + x.count, 0),
        );
    }
    assert.equal(inspectGraphemeFrequencies('\ud800').status, 'unavailable');
    assert.equal(inspectGraphemeFrequencies('\ud800').frequencies, null);
    assert.throws(() => inspectGraphemeFrequencies(null));
});
