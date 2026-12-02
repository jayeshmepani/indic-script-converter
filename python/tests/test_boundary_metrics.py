import json
from pathlib import Path

from lipimala import boundary_metrics
import pytest


def test_boundary_metrics_shared_vectors():
    cases = json.loads(Path(__file__).with_name('boundary-metrics.json').read_text(encoding='utf8'))
    for case in cases:
        assert boundary_metrics(case['reference'], case['predicted']) == case['result']
    for offsets in ([1, 1], [-1], [True], [9007199254740992]):
        with pytest.raises(ValueError):
            boundary_metrics(offsets, [])
    with pytest.raises(TypeError):
        boundary_metrics(None, [])
