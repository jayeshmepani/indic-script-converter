from lipimala import not_applicable, observed, unavailable, uncertain
import pytest


def test_four_way_semantics():
    for value in (0, False, ''):
        assert observed(value) == {'kind': 'observed', 'value': value, 'reason': None}
    with pytest.raises(ValueError):
        observed(None)
    for function, kind in (
        (not_applicable, 'N/A'),
        (unavailable, 'unavailable'),
        (uncertain, 'uncertain'),
    ):
        assert function() == {'kind': kind, 'value': None, 'reason': None}
        assert function('needs evidence') == {
            'kind': kind,
            'value': None,
            'reason': 'needs evidence',
        }
        with pytest.raises(TypeError):
            function(2)
