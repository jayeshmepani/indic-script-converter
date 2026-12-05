import json
from pathlib import Path

from lipimala import candidate_decision
import pytest


def test_candidate_decision_shared_vectors():
    cases = json.loads(
        Path(__file__).with_name('candidate-decision.json').read_text(encoding='utf8')
    )
    for case in cases:
        assert candidate_decision(case['costs']) == case['result']
    for bad in (-0.1, float('nan'), float('inf'), True, None):
        with pytest.raises(ValueError):
            candidate_decision([bad])
