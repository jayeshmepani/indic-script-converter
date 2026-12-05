/** Four-way result semantics for analysis values. */
export function observed(value) {
    if (value === null || value === undefined) {
        throw new TypeError('An observed value cannot be null');
    }
    return { kind: 'observed', value, reason: null };
}

export function notApplicable(reason = null) {
    validateReason(reason);
    return { kind: 'N/A', value: null, reason };
}

export function unavailable(reason = null) {
    validateReason(reason);
    return { kind: 'unavailable', value: null, reason };
}

export function uncertain(reason = null) {
    validateReason(reason);
    return { kind: 'uncertain', value: null, reason };
}

export const not_applicable = notApplicable;

function validateReason(reason) {
    if (reason !== null && typeof reason !== 'string') {
        throw new TypeError('A reason must be a string or null');
    }
}
