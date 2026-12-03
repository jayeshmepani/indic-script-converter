import json
from pathlib import Path

from lipimala import cohen_kappa
import pytest


def test_cohen_kappa_shared_vectors():
    cases = json.loads(Path(__file__).with_name('cohen-kappa.json').read_text())
    for case in cases:
        assert cohen_kappa(case['raterA'], case['raterB']) == case['expected'], case['name']


def test_cohen_kappa_rejects_invalid_ratings():
    with pytest.raises(ValueError):
        cohen_kappa(['a'], [])
    with pytest.raises(TypeError):
        cohen_kappa([None], [7])
