"""Four-way result semantics for analysis values."""


def observed(value):
    """Return an observed value, including valid zero and false values."""
    if value is None:
        raise ValueError('An observed value cannot be null')
    return {'kind': 'observed', 'value': value, 'reason': None}


def not_applicable(reason=None):
    """Indicate that a measure does not apply."""
    _validate_reason(reason)
    return {'kind': 'N/A', 'value': None, 'reason': reason}


def unavailable(reason=None):
    """Indicate that a measure lacks the required evidence."""
    _validate_reason(reason)
    return {'kind': 'unavailable', 'value': None, 'reason': reason}


def uncertain(reason=None):
    """Indicate that unresolved alternatives prevent a determinate result."""
    _validate_reason(reason)
    return {'kind': 'uncertain', 'value': None, 'reason': reason}


def _validate_reason(reason):
    if reason is not None and not isinstance(reason, str):
        raise TypeError('A reason must be a string or null')
