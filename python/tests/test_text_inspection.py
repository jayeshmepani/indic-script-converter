from lipimala import inspect_unicode_scalars
import pytest


def test_inspects_original_unicode_scalars():
    assert inspect_unicode_scalars('કિ𑬀') == {
        'original': 'કિ𑬀',
        'scalarCount': 3,
        'scalars': [0xA95, 0xABF, 0x11B00],
    }
    assert inspect_unicode_scalars('') == {'original': '', 'scalarCount': 0, 'scalars': []}
    with pytest.raises(ValueError):
        inspect_unicode_scalars('\ud800')
