import json
from pathlib import Path

from lipimala import adjust_p_values
import pytest


def test_multiple_testing_shared_vectors():
    cases = json.loads(Path(__file__).with_name('multiple-testing.json').read_text(encoding='utf8'))
    for case in cases:
        result = adjust_p_values(case['values'], case['method'])
        assert result['familySize'] == len(case['values'])
        assert result['method'] == case['method']
        if case['expected'] is None:
            assert result['kind'] == 'unavailable' and result['value'] is None
        else:
            assert result['kind'] == 'observed'
            assert result['value'] == pytest.approx(case['expected'], abs=1e-14)
    for bad in (-0.1, 1.1, float('nan'), float('inf'), True, None):
        with pytest.raises(ValueError):
            adjust_p_values([bad], 'bonferroni')
    with pytest.raises(ValueError):
        adjust_p_values([0.5], 'unknown')
