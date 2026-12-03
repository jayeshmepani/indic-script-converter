import json
from pathlib import Path

from lipimala import reference_min_max
import pytest


def test_reference_min_max_shared_vectors():
    cases = json.loads(Path(__file__).with_name('reference-min-max.json').read_text())
    for case in cases:
        result = reference_min_max(case['input'], case['minimum'], case['maximum'])
        assert result == case['expected'], case['name']


def test_reference_min_max_rejects_invalid_bounds_and_values():
    for values in ((1, 2, 0), (True, 0, 2), (1, float('nan'), 2), (1, 0, float('inf'))):
        with pytest.raises(ValueError):
            reference_min_max(*values)
