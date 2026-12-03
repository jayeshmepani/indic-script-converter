import json
from pathlib import Path

from lipimala import weighted_phone_edit_distance
import pytest


def test_weighted_phone_edit_shared_cases():
    cases = json.loads(Path(__file__).with_name('weighted-phone-edit.json').read_text())
    for c in cases:
        r = weighted_phone_edit_distance(
            c['source'], c['target'], c['ins'], c['del'], c['subs'], c['threshold']
        )
        assert r['cost'] == c['cost'], c['name']
        assert r['normalizedCost'] == c['normalized'], c['name']
        assert r['withinThreshold'] == c['within'], c['name']
        assert r['trace'] == c['trace'], c['name']
        assert r['zeroCost'] == (c['cost'] == 0 if c['cost'] is not None else None)


def test_weighted_phone_edit_invalid():
    for args in (
        ([''], [], 1, 1, [], 0),
        ([], [], -1, 1, [], 0),
        ([], [], 1, 1, [['a', 'a', 0]], 0),
        ([], [], 1, 1, [['a', 'b', 1], ['a', 'b', 2]], 0),
    ):
        with pytest.raises(ValueError):
            weighted_phone_edit_distance(*args)
