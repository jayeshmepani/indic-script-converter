import json
from pathlib import Path

from lipimala import project_scalar_span
import pytest


def test_scalar_span_projection_shared_cases():
    cases = json.loads(
        Path(__file__).with_name('scalar-span-projection.json').read_text(encoding='utf8')
    )
    for case in cases:
        result = project_scalar_span(
            case['source'],
            case['target'],
            case['spans'],
            case['start'],
            case['end'],
            case['direction'],
        )
        for key in ('kind', 'outputInterval', 'spanIndices', 'issue'):
            assert result[key] == case[key], case['name']
    for start, end in ((0, 0), (-1, 1), (0, 2), (True, 1)):
        with pytest.raises(ValueError):
            project_scalar_span('a', 'x', [[0, 1, 0, 1]], start, end)
    with pytest.raises(ValueError):
        project_scalar_span('a', 'x', [[0, 1, 0, 1]], 0, 1, 'bad')
    result = project_scalar_span('\ud800', 'x', [], 0, 1)
    assert result['kind'] == 'unavailable' and result['issue']['code'] == 'invalid-scalar-input'
