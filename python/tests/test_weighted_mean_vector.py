from fractions import Fraction
from itertools import product
import json
from pathlib import Path

from lipimala import weighted_mean_vector
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('weighted-mean-vector.json').read_text()):
        r = weighted_mean_vector(c['vectors'], c['weights'])
        assert r['reason'] == c['reason']
        assert r['kind'] == ('unavailable' if c['value'] is None else 'observed')
        if c['value'] is None:
            assert r['value'] is None
        else:
            for actual, expected in zip(r['value'], c['value'], strict=True):
                assert actual == pytest.approx(expected, rel=1e-12, abs=0)
    for vectors, weights in (
        ([[1]], []),
        ([[1], [1, 2]], [1, 1]),
        ([[True]], [1]),
        ([[1]], [-1]),
        ([[float('nan')]], [1]),
    ):
        with pytest.raises(ValueError):
            weighted_mean_vector(vectors, weights)


def test_against_exact_integer_rationals():
    for a, b, w1, w2 in product(range(-2, 3), range(-2, 3), range(4), range(4)):
        if not w1 + w2:
            continue
        expected = float(Fraction(a * w1 + b * w2, w1 + w2))
        actual = weighted_mean_vector([[a], [b]], [w1, w2])['value'][0]
        assert actual == pytest.approx(expected, abs=1e-14)


def test_underflow_is_not_reported_as_zero():
    w1, w2, x2 = 1e308, 1e-300, 1e308
    exact = Fraction(w2) * Fraction(x2) / (Fraction(w1) + Fraction(w2))
    assert float(exact) > 0
    result = weighted_mean_vector([[0], [x2]], [w1, w2])
    assert result['value'] is None
    assert result['reason'] == 'Scaled nonzero contribution underflows binary64'
