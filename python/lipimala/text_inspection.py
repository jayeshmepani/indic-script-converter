"""Inspection of the original Unicode scalar sequence."""


def inspect_unicode_scalars(text: str) -> dict:
    """Return the original text, its scalar count, and scalar values."""
    if not isinstance(text, str):
        raise TypeError('Expected a string')
    scalars = [ord(character) for character in text]
    if any(0xD800 <= value <= 0xDFFF for value in scalars):
        return {
            'original': text,
            'scalarStatus': 'unavailable',
            'scalarCount': None,
            'scalars': None,
        }
    return {
        'original': text,
        'scalarStatus': 'observed',
        'scalarCount': len(scalars),
        'scalars': scalars,
    }


inspectUnicodeScalars = inspect_unicode_scalars

__all__ = ['inspectUnicodeScalars', 'inspect_unicode_scalars']
