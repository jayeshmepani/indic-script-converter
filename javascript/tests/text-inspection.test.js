import assert from 'node:assert/strict';
import test from 'node:test';
import { readFileSync } from 'node:fs';
import {
    inspectGraphemes,
    inspectMovingAverageTtr,
    inspectTokenStatistics,
    inspectUnicodeScalars,
} from '../src/index.js';

test('inspects original Unicode scalar values without normalization', () => {
    assert.deepEqual(inspectUnicodeScalars('कि𑬀'), {
        original: 'कि𑬀',
        scalarStatus: 'observed',
        scalarCount: 3,
        scalars: [0x915, 0x93f, 0x11b00],
    });
    assert.deepEqual(inspectUnicodeScalars(''), {
        original: '',
        scalarStatus: 'observed',
        scalarCount: 0,
        scalars: [],
    });
    assert.deepEqual(
        inspectUnicodeScalars('a\u0304॑\u{E0001}').scalars,
        [0x61, 0x304, 0x951, 0xe0001],
    );
    for (const text of ['\ud800', '\udfff']) {
        assert.deepEqual(inspectUnicodeScalars(text), {
            original: text,
            scalarStatus: 'unavailable',
            scalarCount: null,
            scalars: null,
        });
        assert.deepEqual(inspectGraphemes(text), {
            original: text,
            status: 'unavailable',
            count: null,
            boundaries: null,
            clusters: null,
        });
    }
});

test('Unicode 18 extended grapheme break conformance', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./grapheme-break-test.txt', import.meta.url), 'utf8'),
    );
    for (const [scalars, expected] of cases) {
        const input = String.fromCodePoint(...scalars);
        const result = inspectGraphemes(input);
        assert.deepEqual(result.boundaries, expected);
        assert.equal(result.clusters.join(''), input);
    }
    const count = cases.length;
    assert.equal(count, 853);
    assert.equal(inspectGraphemes('🇮'.repeat(2049)).count, 1025);
});

test('type-token ratio and entropy retain the caller token sequence', () => {
    const tokens = ['राम', 'राम', 'कृष्ण', 'શિવ'];
    const result = inspectTokenStatistics(tokens);
    assert.deepEqual(result, {
        original: tokens,
        tokenCount: 4,
        typeCount: 3,
        status: 'observed',
        typeTokenRatio: 0.75,
        entropyBits: 1.5,
        hapaxCount: 2,
        dislegomenaCount: 1,
        hapaxTypeRatio: 2 / 3,
        hapaxTokenRatio: 0.5,
        dislegomenaTypeRatio: 1 / 3,
        yuleK: 1250,
        simpsonConcentration: 1 / 6,
        simpsonDiversity: 1 - 1 / 6,
    });
    assert.deepEqual(inspectTokenStatistics([]), {
        original: [],
        tokenCount: 0,
        typeCount: 0,
        status: 'unavailable',
        typeTokenRatio: null,
        entropyBits: null,
        hapaxCount: 0,
        dislegomenaCount: 0,
        hapaxTypeRatio: null,
        hapaxTokenRatio: null,
        dislegomenaTypeRatio: null,
        yuleK: null,
        simpsonConcentration: null,
        simpsonDiversity: null,
    });
    assert.throws(() => inspectTokenStatistics([1]), TypeError);
    assert.equal(inspectTokenStatistics(['a']).simpsonConcentration, null);
    assert.equal(
        inspectTokenStatistics(['a', 'b', 'b', 'c', 'c', 'c', 'c']).entropyBits,
        1.3787834934861753,
    );
});

test('entropy matches cross-runtime binary64 vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./entropy-parity.txt', import.meta.url), 'utf8'),
    );
    for (const [a, b, expected] of cases) {
        const tokens = [...Array(a).fill('a'), ...Array(b).fill('b')];
        assert.equal(inspectTokenStatistics(tokens).entropyBits, expected);
    }
    assert.equal(cases.length, 144);
});

test('moving average TTR uses exact token windows', () => {
    const tokens = ['rain', 'rain', 'falls', 'softly'];
    assert.deepEqual(inspectMovingAverageTtr(tokens, 2), {
        original: tokens,
        windowSize: 2,
        windowCount: 3,
        status: 'observed',
        movingAverageTtr: 5 / 6,
    });
    assert.equal(inspectMovingAverageTtr(tokens, 1).movingAverageTtr, 1);
    assert.equal(inspectMovingAverageTtr(tokens, 4).movingAverageTtr, 0.75);
    assert.equal(inspectMovingAverageTtr(tokens, 5).status, 'unavailable');
    assert.throws(() => inspectMovingAverageTtr(tokens, 0), RangeError);
});

test('token statistics reject sparse arrays', () => {
    assert.throws(() => inspectTokenStatistics(new Array(1)), TypeError);
    assert.throws(() => inspectMovingAverageTtr(new Array(1), 1), TypeError);
});
