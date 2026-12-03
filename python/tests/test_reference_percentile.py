import json
from pathlib import Path

from lipimala import reference_percentile_clip
import pytest


def test_reference_percentile_shared_vectors():
    cases = json.loads(Path(__file__).with_name('reference-percentile.json').read_text())
    for case in cases:
        result = reference_percentile_clip(
            case['input'], case['reference'], case['lower'], case['upper']
        )
        assert [result['referenceMinimum'], result['referenceMaximum']] == case['bounds']
        assert result['value'] == case['value']
        assert result['clipped'] == case['clipped']
        assert result['quantileMethod'] == 'type-7-linear'


def test_reference_percentile_invalid_inputs():
    for args in (
        (1, [], 0.1, 0.9),
        (1, [1], 0.9, 0.1),
        (1, [True], 0.1, 0.9),
        (float('nan'), [1], 0.1, 0.9),
    ):
        with pytest.raises(ValueError):
            reference_percentile_clip(*args)
