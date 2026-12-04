import json
from pathlib import Path

from lipimala import multiclass_confusion_metrics
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('multiclass-confusion.json').read_text()):
        r = multiclass_confusion_metrics(c['matrix'])
        assert (r['totalCount'], r['correctCount']) == (c['total'], c['correct'])
        for actual, expected in zip(r['classes'], c['classes'], strict=True):
            for key in expected:
                assert (
                    actual[key] == pytest.approx(expected[key], abs=1e-12)
                    if expected[key] is not None
                    else actual[key] is None
                )
        for key in ('micro', 'macro'):
            actual = r[key + 'F1']['value']
            assert (
                actual == pytest.approx(c[key], abs=1e-12) if c[key] is not None else actual is None
            )
    for bad in ([[1, 2]], [[-1]], [[True]], [[9007199254740992]]):
        with pytest.raises((TypeError, ValueError)):
            multiclass_confusion_metrics(bad)


def test_all_small_two_class_tables():
    from fractions import Fraction
    from itertools import product

    for a, b, c, d in product(range(4), repeat=4):
        r = multiclass_confusion_metrics([[a, b], [c, d]])
        total = a + b + c + d
        if total:
            assert r['microF1']['value'] == pytest.approx(float(Fraction(a + d, total)))
        else:
            assert r['microF1']['value'] is None
        f1s = []
        for tp, ref, pred in ((a, a + b, a + c), (d, c + d, b + d)):
            f1s.append(Fraction(2 * tp, ref + pred) if ref and pred else None)
        if all(f is not None for f in f1s):
            assert r['macroF1']['value'] == pytest.approx(float(sum(f1s) / 2))
        else:
            assert r['macroF1']['value'] is None
