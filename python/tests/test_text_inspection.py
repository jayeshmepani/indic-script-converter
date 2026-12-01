from lipimala import inspect_unicode_scalars


def test_inspects_original_unicode_scalars():
    assert inspect_unicode_scalars('कि𑬀') == {
        'original': 'कि𑬀',
        'scalarStatus': 'observed',
        'scalarCount': 3,
        'scalars': [0x915, 0x93F, 0x11B00],
    }
    assert inspect_unicode_scalars('') == {
        'original': '',
        'scalarStatus': 'observed',
        'scalarCount': 0,
        'scalars': [],
    }
    assert inspect_unicode_scalars('a\u0304॑\U000e0001')['scalars'] == [0x61, 0x304, 0x951, 0xE0001]
    for text in ('\ud800', '\udfff'):
        assert inspect_unicode_scalars(text) == {
            'original': text,
            'scalarStatus': 'unavailable',
            'scalarCount': None,
            'scalars': None,
        }
