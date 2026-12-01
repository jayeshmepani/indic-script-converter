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
