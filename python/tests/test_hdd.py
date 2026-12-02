import itertools
import json
import math
from pathlib import Path

from lipimala.metrics import hd_d
import pytest


def test_hdd_fixtures():
    for case in json.loads((Path(__file__).parent / 'hdd.json').read_text()):
        result = hd_d(case['tokens'], case['sampleSize'])
        assert result['tokenCount'] == case['n']
        assert result['typeCount'] == case['v']
        assert result['sampleSize'] == case['sampleSize']
        assert result['kind'] == ('unavailable' if case['value'] is None else 'observed')
        if case['value'] is None:
            assert result['value'] is None
            assert result['expectedTypes'] is None
        else:
            assert result['value'] == pytest.approx(case['value'], rel=0, abs=1e-14)
            assert result['expectedTypes'] == pytest.approx(case['expected'], rel=0, abs=1e-14)
    for value in [0, -1, 1.5, True, 9007199254740992]:
        with pytest.raises(ValueError):
            hd_d(['a'], value)
    with pytest.raises(TypeError):
        hd_d(['a', 2], 1)


def test_hdd_against_exhaustive_sampling():
    for n in range(1, 7):
        for tokens in itertools.product('abc', repeat=n):
            for sample_size in range(1, n + 1):
                total_types = sum(
                    len(set(sample)) for sample in itertools.combinations(tokens, sample_size)
                )
                expected = total_types / math.comb(n, sample_size) / sample_size
                assert hd_d(list(tokens), sample_size)['value'] == pytest.approx(
                    expected, rel=0, abs=1e-14
                )
