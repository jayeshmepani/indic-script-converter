import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { inspectLfLines } from '../src/index.js';
test('LF-separated line fields shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./lf-lines.json', import.meta.url)));
    for (const c of cases) {
        const r = inspectLfLines(c.text);
        assert.equal(r.original, c.text);
        assert.equal(r.status, 'observed');
        assert.equal(r.lineCount, c.lines);
        assert.equal(r.lfCount, c.lf);
        assert.equal(r.separator, 'U+000A');
    }
    assert.equal(inspectLfLines('\ud800').status, 'unavailable');
    assert.equal(inspectLfLines('\ud800').lineCount, null);
    assert.throws(() => inspectLfLines(null));
});
