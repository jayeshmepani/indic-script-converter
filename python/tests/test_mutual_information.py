from itertools import product
import json
import math
from pathlib import Path

from lipimala import mutual_information
import pytest


def test_shared():
    cases = json.loads(Path(__file__).with_name('mutual-information.json').read_text())
    for case in cases:
        result = mutual_information(case['counts'])
        assert result['rowTotals'] == case['rows']
        assert result['columnTotals'] == case['columns']
        if case['value'] is None:
            assert result['kind'] == 'unavailable'
            assert result['value'] is None
        else:
            assert result['kind'] == 'observed'
            assert result['value'] == pytest.approx(case['value'], abs=1e-12)
    for counts in ([[1], [1, 2]], [[-1]], [[True]], [[9007199254740991, 1]]):
        with pytest.raises(ValueError):
            mutual_information(counts)


def test_small_tables_against_direct_joint_definition():
    for flat in product(range(4), repeat=4):
        total = sum(flat)
        if not total:
            continue
        rows = [sum(flat[:2]), sum(flat[2:])]
        columns = [flat[0] + flat[2], flat[1] + flat[3]]
        expected = sum(
            (n / total) * math.log2((n * total) / (rows[i // 2] * columns[i % 2]))
            for i, n in enumerate(flat)
            if n
        )
        result = mutual_information([list(flat[:2]), list(flat[2:])])
        assert result['value'] == pytest.approx(expected, abs=1e-12)
