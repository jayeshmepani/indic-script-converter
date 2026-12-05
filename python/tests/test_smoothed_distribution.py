import json
from pathlib import Path

from lipimala import smoothed_distribution
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('smoothed-distribution.json').read_text()):
        r = smoothed_distribution(c['weights'], c['alpha'])
        assert r['kind'] == c['kind']
        assert r['reason'] == c['reason']
        assert r['underflowIndices'] == c['underflow']
        for actual, expected in zip(r['probabilities'], c['prob'], strict=True):
            if expected is None:
                assert actual is None
            elif expected < 1e-300:
                assert actual == expected
            else:
                assert actual == pytest.approx(expected, abs=1e-12)
    for weights, alpha in (
        ([-1], 0),
        ([True], 0),
        ([1], -1),
        ([float('nan')], 0),
        ([1], float('inf')),
    ):
        with pytest.raises((TypeError, ValueError)):
            smoothed_distribution(weights, alpha)


def test_small_integer_weights_against_exact_rationals():
    from fractions import Fraction
    from itertools import product

    for size in range(1, 5):
        for weights in product(range(4), repeat=size):
            for alpha in (0, 0.5, 1):
                r = smoothed_distribution(list(weights), alpha)
                if not any(weights):
                    assert r['kind'] == 'unavailable'
                    continue
                a = Fraction(alpha)
                denominator = sum(weights) + size * a
                expected = [float((count + a) / denominator) for count in weights]
                assert r['kind'] == 'observed'
                assert r['probabilities'] == pytest.approx(expected, abs=1e-15)


def test_subnormal_adjusted_weight_against_exact_rationals():
    from fractions import Fraction

    smallest = float.fromhex('0x0.0000000000001p-1022')
    weights = [smallest, 2.0]
    alpha = smallest
    denominator = sum(map(Fraction, weights)) + len(weights) * Fraction(alpha)
    expected = [float((Fraction(x) + Fraction(alpha)) / denominator) for x in weights]
    result = smoothed_distribution(weights, alpha)
    assert expected == [smallest, 1.0]
    assert result['kind'] == 'observed'
    assert result['probabilities'] == expected
