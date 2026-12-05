import json
from pathlib import Path

from lipimala import kendall_tau_b
import pytest


def test_kendall_shared_vectors():
    for case in json.loads(Path(__file__).with_name('kendall-tau-b.json').read_text()):
        result = kendall_tau_b(case['x'], case['y'])
        assert [
            result[key]
            for key in ('concordant', 'discordant', 'tiesXOnly', 'tiesYOnly', 'tiesBoth')
        ] == case['counts']
        assert result['excludedItems'] == case['excluded']
        assert result['value'] is None or -1 <= result['value'] <= 1
        assert (
            result['value'] == pytest.approx(case['value'], abs=1e-14)
            if case['value'] is not None
            else result['value'] is None
        )


def test_kendall_invalid():
    for x, y in (([1], []), ([None], [True]), ([float('inf')], [1])):
        with pytest.raises((TypeError, ValueError)):
            kendall_tau_b(x, y)
