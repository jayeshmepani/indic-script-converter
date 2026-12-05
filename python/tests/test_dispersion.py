import json
from pathlib import Path

from lipimala import length_dispersion
import pytest


def test_length_dispersion_shared_vectors():
    cases = json.loads(Path(__file__).with_name('dispersion.json').read_text(encoding='utf8'))
    for case in cases:
        result = length_dispersion(case['lengths'])
        assert result['kind'] == case['kind']
        assert result['count'] == len(case['lengths'])
        for key in (
            'mean',
            'median',
            'variance',
            'standardDeviation',
            'coefficientOfVariation',
            'histogramEntropyBits',
            'cvReason',
        ):
            assert (
                result[key] == pytest.approx(case[key])
                if isinstance(case[key], (int, float))
                else result[key] == case[key]
            )
    for bad in (-1, 1.5, True, 9007199254740992):
        with pytest.raises(ValueError):
            length_dispersion([bad])
