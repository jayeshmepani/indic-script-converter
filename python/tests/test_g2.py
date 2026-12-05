from decimal import Decimal, localcontext
import itertools
import json
from pathlib import Path

from lipimala import likelihood_ratio_g2
import pytest


def test_g2_shared():
    cases = json.loads(Path(__file__).with_name('g2.json').read_text())
    for case in cases:
        r = likelihood_ratio_g2(*case['counts'])
        if case['value'] is None:
            assert r['value'] is None
        else:
            assert r['value'] == pytest.approx(case['value'], rel=1e-10, abs=1e-20), case['name']
        assert r['degenerate'] == case['degenerate']
        assert r['observed'] == [case['counts'][:2], case['counts'][2:]]


def test_g2_exhaustive_against_high_precision():
    with localcontext() as ctx:
        ctx.prec = 65
        for a, b, c, d in itertools.product(range(6), repeat=4):
            counts = [a, b, c, d]
            n = sum(counts)
            if not n:
                continue
            rows, cols = [a + b, c + d], [a + c, b + d]
            expected = 2 * sum(
                Decimal(o)
                * (Decimal(o) / (Decimal(rows[i // 2]) * Decimal(cols[i % 2]) / Decimal(n))).ln()
                for i, o in enumerate(counts)
                if o
            )
            assert likelihood_ratio_g2(a, b, c, d)['value'] == pytest.approx(
                float(expected), abs=1e-12
            )


def test_g2_invalid():
    for cells in (
        (-1, 0, 0, 0),
        (9007199254740992, 0, 0, 0),
        (9007199254740991, 1, 0, 0),
        (1.5, 1, 1, 1),
        (True, 1, 1, 1),
    ):
        with pytest.raises(ValueError):
            likelihood_ratio_g2(*cells)
