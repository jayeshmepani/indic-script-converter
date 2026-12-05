import json
from pathlib import Path

from lipimala import constraint_satisfaction
import pytest


def test_constraint_satisfaction_shared_vectors():
    cases = json.loads(Path(__file__).with_name('constraints.json').read_text(encoding='utf8'))
    for case in cases:
        result = constraint_satisfaction(case['passed'], case['tested'])
        for key in ('kind', 'value', 'reason', 'violations'):
            assert result[key] == case[key]
        assert result['numerator'] == case['passed']
        assert result['denominator'] == case['tested']
        assert result['unit'] == 'constraint'
    for passed, tested in ((-1, 1), (1, 0), (0, -1), (True, 1), (0, 9007199254740992)):
        with pytest.raises(ValueError):
            constraint_satisfaction(passed, tested)
