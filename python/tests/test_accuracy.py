import json
from pathlib import Path

from lipimala import binary_classification_metrics
import pytest


def test_binary_classification_shared_vectors():
    cases = json.loads(
        Path(__file__).with_name('binary-classification.json').read_text(encoding='utf8')
    )
    for case in cases:
        assert binary_classification_metrics(case['expected'], case['predicted']) == case['result']
    with pytest.raises(ValueError):
        binary_classification_metrics([True], [])
    with pytest.raises(TypeError):
        binary_classification_metrics([1], [True])
