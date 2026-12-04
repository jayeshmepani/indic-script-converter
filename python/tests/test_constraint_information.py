import json
from pathlib import Path

from lipimala import constraint_information
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('constraint-information.json').read_text()):
        r = constraint_information(c['valid'], c['total'])
        assert r['feasibility'] == c['feasibility']
        if c['value'] is None:
            assert r['value'] is None
        else:
            assert r['value'] == pytest.approx(c['value'], rel=1e-12, abs=0)
    for args in ((1, 0), (-1, 1), (True, 1), (1, 9007199254740992)):
        with pytest.raises(ValueError):
            constraint_information(*args)


def test_against_high_precision_decimal():
    from decimal import Decimal, localcontext

    samples = [(v, t) for t in range(1, 51) for v in range(1, t + 1)]
    samples.extend([(1000, 1001), (999, 1000), (999999999, 1000000000)])
    with localcontext() as ctx:
        ctx.prec = 80
        for valid, total in samples:
            expected = float((Decimal(total) / Decimal(valid)).ln() / Decimal(2).ln())
            assert constraint_information(valid, total)['value'] == pytest.approx(
                expected, abs=1e-14, rel=1e-12
            )
