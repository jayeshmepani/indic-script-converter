import json
from pathlib import Path

from lipimala import pointwise_mutual_information
import pytest


def test_pmi_shared():
    for c in json.loads(Path(__file__).with_name('pmi.json').read_text()):
        r = pointwise_mutual_information(c['joint'], c['x'], c['y'], c['total'])
        assert (
            r['value'] == pytest.approx(c['value'], abs=1e-12)
            if c['value'] is not None
            else r['value'] is None
        )
        assert r['jointCount'] == c['joint']
        assert r['smoothing'] == 'none'


def test_pmi_invalid():
    for c in ((2, 1, 2, 3), (0, 8, 8, 10), (-1, 1, 1, 2), (0, 0, 0, 9007199254740992)):
        with pytest.raises(ValueError):
            pointwise_mutual_information(*c)


def test_all_small_joint_tables_against_probability_formula():
    import math

    for total in range(1, 13):
        for x in range(total + 1):
            for y in range(total + 1):
                for joint in range(total + 1):
                    valid = joint <= min(x, y) and joint >= max(0, x + y - total)
                    if not valid:
                        with pytest.raises(ValueError):
                            pointwise_mutual_information(joint, x, y, total)
                    elif not joint:
                        assert pointwise_mutual_information(joint, x, y, total)['value'] is None
                    else:
                        expected = math.log2((joint / total) / ((x / total) * (y / total)))
                        assert pointwise_mutual_information(joint, x, y, total)[
                            'value'
                        ] == pytest.approx(expected, abs=1e-12)
