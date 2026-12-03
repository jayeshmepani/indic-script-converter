import json
from pathlib import Path

from lipimala import fleiss_kappa
import pytest


def test_fleiss_kappa_shared_vectors():
    cases = json.loads(Path(__file__).with_name('fleiss-kappa.json').read_text())
    for case in cases:
        result = fleiss_kappa(case['counts'])
        assert result['kind'] == case['kind']
        assert result['ratingsPerItem'] == case['ratings']
        assert result['itemAgreements'] == pytest.approx(case['itemAgreements'], abs=1e-14)
        assert result['categoryProportions'] == pytest.approx(
            case['categoryProportions'], abs=1e-14
        )
        for field, key in [
            ('value', 'value'),
            ('observedAgreement', 'observed'),
            ('expectedAgreement', 'expected'),
        ]:
            assert (
                result[field] == pytest.approx(case[key], abs=1e-14)
                if case[key] is not None
                else result[field] is None
            )


def test_fleiss_rejects_bad_counts():
    for counts in ([[]], [[2], [1]], [[1, -1]], [[True, 1]], [[1.5, 1]], [[9007199254740991, 1]]):
        with pytest.raises(ValueError):
            fleiss_kappa(counts)
