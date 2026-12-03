import json
from pathlib import Path

from lipimala import aggregate_feature_utilities
import pytest


def test_weighted_aggregation_shared_vectors():
    cases = json.loads(Path(__file__).with_name('weighted-aggregation.json').read_text())
    for case in cases:
        assert (
            aggregate_feature_utilities(case['features'], case['mandatoryConstraints'])
            == case['expected']
        ), case['name']


def test_weighted_aggregation_rejects_invalid_input():
    for feature in (
        {'kind': 'observed', 'weight': -1, 'value': 0.5},
        {'kind': 'observed', 'weight': 1, 'value': True},
        {'kind': 'observed', 'weight': 1, 'value': float('nan')},
        {'kind': 'unavailable', 'weight': 1, 'value': 0},
        {'kind': 'uncertain', 'weight': 1},
    ):
        with pytest.raises(ValueError):
            aggregate_feature_utilities([feature])
    with pytest.raises(ValueError):
        aggregate_feature_utilities([], ['invalid'])
