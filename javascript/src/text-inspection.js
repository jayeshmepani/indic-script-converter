import { GRAPHEME_DATA } from './grapheme-data.js';

const properties = JSON.parse(GRAPHEME_DATA);

function property(value, ranges) {
    let low = 0;
    let high = ranges.length;
    while (low < high) {
        const middle = Math.floor((low + high) / 2);
        if (ranges[middle][0] <= value) low = middle + 1;
        else high = middle;
    }
    return low && value <= ranges[low - 1][1] ? ranges[low - 1][2] : null;
}

function graphemeBoundaries(scalars) {
    if (!scalars.length) return [0];
    const props = scalars.map((value) => property(value, properties.gcb) ?? 'Other');
    const indic = scalars.map((value) => property(value, properties.incb));
    const pict = scalars.map((value) => Boolean(property(value, properties.ep)));
    const boundaries = [0];
    for (let i = 1; i < scalars.length; i += 1) {
        const left = props[i - 1];
        const right = props[i];
        let join = false;
        if (left === 'CR' && right === 'LF') {
            join = true;
        } else if (
            ['Control', 'CR', 'LF'].includes(left) ||
            ['Control', 'CR', 'LF'].includes(right)
        ) {
            join = false;
        } else if (left === 'L' && ['L', 'V', 'LV', 'LVT'].includes(right)) {
            join = true;
        } else if (['LV', 'V'].includes(left) && ['V', 'T'].includes(right)) {
            join = true;
        } else if (['LVT', 'T'].includes(left) && right === 'T') {
            join = true;
        } else if (['Extend', 'ZWJ', 'SpacingMark'].includes(right) || left === 'Prepend') {
            join = true;
        } else if (indic[i] === 'Consonant') {
            let j = i - 1;
            while (j >= 0 && indic[j] === 'Extend') j -= 1;
            join = j >= 0 && indic[j] === 'Linker';
        }
        if (!join && pict[i] && left === 'ZWJ') {
            let j = i - 2;
            while (j >= 0 && props[j] === 'Extend') j -= 1;
            join = j >= 0 && pict[j];
        }
        if (!join && left === 'Regional_Indicator' && right === 'Regional_Indicator') {
            let j = i - 1;
            while (j >= 0 && props[j] === 'Regional_Indicator') j -= 1;
            join = (i - 1 - j) % 2 === 1;
        }
        if (!join) boundaries.push(i);
    }
    boundaries.push(scalars.length);
    return boundaries;
}

/** Return the Unicode scalar values in the original text, in logical order. */
export function inspectUnicodeScalars(text) {
    if (typeof text !== 'string') throw new TypeError('Expected a string');
    const scalars = Array.from(text, (character) => character.codePointAt(0));
    if (scalars.some((value) => value >= 0xd800 && value <= 0xdfff)) {
        return { original: text, scalarStatus: 'unavailable', scalarCount: null, scalars: null };
    }
    return { original: text, scalarStatus: 'observed', scalarCount: scalars.length, scalars };
}

export const inspect_unicode_scalars = inspectUnicodeScalars;

/** Inspect Unicode 18.0 extended grapheme clusters in the original text. */
export function inspectGraphemes(text) {
    const { scalars } = inspectUnicodeScalars(text);
    if (scalars === null) {
        return {
            original: text,
            status: 'unavailable',
            count: null,
            boundaries: null,
            clusters: null,
        };
    }
    const boundaries = graphemeBoundaries(scalars);
    const chars = Array.from(text);
    const clusters = boundaries
        .slice(1)
        .map((end, index) => chars.slice(boundaries[index], end).join(''));
    return { original: text, status: 'observed', count: clusters.length, boundaries, clusters };
}

export const inspect_graphemes = inspectGraphemes;
