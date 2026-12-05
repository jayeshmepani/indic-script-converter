from itertools import product
import json
from pathlib import Path

from lipimala import paired_rank_biserial
import pytest


def test_shared_vectors():
    cases = json.loads(
        Path(__file__).with_name('paired-rank-biserial.json').read_text(encoding='utf8')
    )
    for case in cases:
        result = paired_rank_biserial(case['differences'])
        for key, expected in case.items():
            if key != 'differences':
                assert result[key] == expected
    for bad in ([True], [1.5], [9007199254740992]):
        with pytest.raises(ValueError):
            paired_rank_biserial(bad)


def test_independent_pairwise_rank_oracle():
    for n in range(1, 5):
        for xs in product(range(-2, 3), repeat=n):
            nonzero = [x for x in xs if x]
            if not nonzero:
                continue
            # Double each midrank: 2*less + equal + 1.
            rank2 = [
                2 * sum(abs(y) < abs(x) for y in nonzero)
                + sum(abs(y) == abs(x) for y in nonzero)
                + 1
                for x in nonzero
            ]
            numerator = sum(
                rank if x > 0 else -rank for x, rank in zip(nonzero, rank2, strict=True)
            )
            result = paired_rank_biserial(list(xs))
            assert result['numerator'] == numerator
            assert result['denominator'] == sum(rank2)
