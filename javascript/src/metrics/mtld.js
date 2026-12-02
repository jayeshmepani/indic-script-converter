/** Mean forward/reverse MTLD at the roadmap's fixed 0.72 threshold. */
export function mtld(tokens) {
    if (
        !Array.isArray(tokens) ||
        Array.from(tokens).some((t) => typeof t !== "string")
    ) {
        throw new TypeError("Expected an array of strings");
    }
    function factors(sequence) {
        const types = new Set();
        let size = 0;
        let complete = 0;
        for (const token of sequence) {
            types.add(token);
            size += 1;
            if (25 * types.size <= 18 * size) {
                complete += 1;
                size = 0;
                types.clear();
            }
        }
        const partial = size ? (1 - types.size / size) / 0.28 : 0;
        return { complete, partial };
    }
    const forward = factors(tokens);
    const reverse = factors([...tokens].reverse());
    const ff = forward.complete + forward.partial;
    const rf = reverse.complete + reverse.partial;
    const valid = ff > 0 && rf > 0;
    const fv = valid ? tokens.length / ff : null;
    const rv = valid ? tokens.length / rf : null;
    return {
        kind: valid ? "observed" : "unavailable",
        value: valid ? (fv + rv) / 2 : null,
        reason: valid ? null : "No factors observed",
        tokenCount: tokens.length,
        threshold: 0.72,
        forwardCompleteFactors: forward.complete,
        forwardPartialFactor: forward.partial,
        reverseCompleteFactors: reverse.complete,
        reversePartialFactor: reverse.partial,
        forwardValue: fv,
        reverseValue: rv,
        unit: "caller-supplied tokens",
    };
}
