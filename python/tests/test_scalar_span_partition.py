import json
from pathlib import Path

from lipimala import validate_scalar_span_partition
import pytest


def test_scalar_span_shared_cases():
    cases = json.loads(
        Path(__file__).with_name('scalar-span-partition.json').read_text(encoding='utf8')
    )
    for case in cases:
        result = validate_scalar_span_partition(case['source'], case['target'], case['spans'])
        for key in ('kind', 'valid', 'sourceScalarCount', 'targetScalarCount', 'issue'):
            assert result[key] == case[key], case['name']
        assert result['source'] == case['source'] and result['target'] == case['target']
    for bad in ([[0, 1, 0]], [[0, -1, 0, 1]], [[0, True, 0, 1]], [[0, 9007199254740992, 0, 1]]):
        with pytest.raises(ValueError):
            validate_scalar_span_partition('', '', bad)
    result = validate_scalar_span_partition('\ud800', 'a', [])
    assert result['kind'] == 'unavailable' and result['valid'] is None


def test_partition_against_enumerated_endpoint_oracle():
    from itertools import pairwise, product

    candidates = list(product(range(3), repeat=4))
    for count in (1, 2):
        for spans in product(candidates, repeat=count):
            expected = (
                spans[0][0] == spans[0][2] == 0
                and spans[-1][1] == spans[-1][3] == 2
                and all(a <= b and c <= d and (a != b or c != d) for a, b, c, d in spans)
                and all(
                    left[1] == right[0] and left[3] == right[2] for left, right in pairwise(spans)
                )
            )
            result = validate_scalar_span_partition('ab', 'xy', [list(span) for span in spans])
            assert result['valid'] is expected
