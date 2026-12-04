import json
from pathlib import Path

from lipimala import burrows_delta
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('burrows-delta.json').read_text()):
        r = burrows_delta(c['left'], c['right'])
        if c['value'] is None:
            assert r['value'] is None
            assert r['reason'] == c['reason']
        elif c['value'] == 0 or c['value'] < 1e-300:
            assert r['value'] == c['value']
        else:
            assert r['value'] == pytest.approx(c['value'], rel=1e-12)
    for a, b in (([1], []), ([True], [1]), ([float('inf')], [1])):
        with pytest.raises((ValueError, TypeError)):
            burrows_delta(a, b)


def test_against_exact_binary64_rationals():
    from fractions import Fraction
    import math
    import random

    rng = random.Random(12997)
    pool = [0.0, 5e-324, -5e-324, 1e308, -1e308]
    pool += [math.ldexp(rng.uniform(-1, 1), rng.randrange(-1074, 1024)) for _ in range(100)]
    for _ in range(300):
        n = rng.randrange(1, 7)
        a = [rng.choice(pool) for _ in range(n)]
        b = [rng.choice(pool) for _ in range(n)]
        exact = (
            sum(
                abs(Fraction.from_float(x) - Fraction.from_float(y))
                for x, y in zip(a, b, strict=True)
            )
            / n
        )
        try:
            expected = float(exact)
        except OverflowError:
            assert burrows_delta(a, b)['value'] is None
            continue
        actual = burrows_delta(a, b)['value']
        assert actual is not None
        assert actual == pytest.approx(expected, rel=1e-12, abs=5e-324)
