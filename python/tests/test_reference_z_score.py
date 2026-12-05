import json
from pathlib import Path

from lipimala import reference_z_score
import pytest


def test_reference_z_score_shared_vectors():
    cases = json.loads(Path(__file__).with_name('reference-z-score.json').read_text())
    for case in cases:
        result = reference_z_score(case['value'], case['mean'], case['sd'])
        if case['expected'] is None:
            assert result['kind'] == 'unavailable' and result['value'] is None
        else:
            assert result['kind'] == 'observed'
            assert result['value'] == pytest.approx(case['expected'])
    for bad in (True, None, float('nan'), float('inf')):
        with pytest.raises(ValueError):
            reference_z_score(bad, 0, 1)
    with pytest.raises(ValueError):
        reference_z_score(1, 0, -1)
