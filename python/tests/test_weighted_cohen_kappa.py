import json
from pathlib import Path

from lipimala import weighted_cohen_kappa
import pytest


def test_weighted_cohen_kappa_shared_vectors():
    cases = json.loads(Path(__file__).with_name('weighted-cohen-kappa.json').read_text())
    for case in cases:
        result = weighted_cohen_kappa(
            case['raterA'], case['raterB'], case['order'], case['weighting']
        )
        for key, expected in case['expected'].items():
            assert result[key] == (
                pytest.approx(expected, abs=1e-14)
                if isinstance(expected, (int, float))
                else expected
            ), case['name']
        assert result['categoryOrder'] == case['order']
        assert result['weighting'] == case['weighting']
        assert result['nominal']['evaluatedItems'] == case['evaluatedItems']


def test_weighted_cohen_kappa_rejects_invalid_scale():
    with pytest.raises(ValueError):
        weighted_cohen_kappa(['unknown'], ['low'], ['low', 'high'], 'linear')
    with pytest.raises(ValueError):
        weighted_cohen_kappa([], [], ['low', 'low'], 'linear')
    with pytest.raises(ValueError):
        weighted_cohen_kappa([], [], ['low', 'high'], 'other')
