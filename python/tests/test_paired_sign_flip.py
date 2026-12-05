import json
from pathlib import Path

from lipimala import exact_paired_sign_flip
import pytest


def test_paired_sign_flip_shared_cases():
    cases = json.loads(Path(__file__).with_name('paired-sign-flip.json').read_text(encoding='utf8'))
    for case in cases:
        result = exact_paired_sign_flip(case['differences'])
        for key in ('kind', 'observedSum', 'extremeCount', 'assignmentCount', 'value'):
            assert result[key] == case[key]
    for bad in ([True], [1.5], [9007199254740992], [9007199254740991, 1], [0] * 21):
        with pytest.raises(ValueError):
            exact_paired_sign_flip(bad)


def test_paired_sign_flip_against_cartesian_product_oracle():
    from itertools import product

    for length in range(1, 5):
        for differences in product(range(-2, 3), repeat=length):
            observed = abs(sum(differences))
            outcomes = [
                sum(sign * difference for sign, difference in zip(signs, differences, strict=True))
                for signs in product((-1, 1), repeat=length)
            ]
            expected = sum(abs(x) >= observed for x in outcomes)
            result = exact_paired_sign_flip(list(differences))
            assert result['extremeCount'] == expected
            assert result['assignmentCount'] == len(outcomes)


def test_directional_sign_flips_shared_vectors():
    cases = json.loads(
        Path(__file__).with_name('paired-sign-flip-alternatives.json').read_text(encoding='utf8')
    )
    for case in cases:
        result = exact_paired_sign_flip(case['differences'], case['inputAlternative'])
        for key in (
            'kind',
            'alternative',
            'observedSum',
            'extremeCount',
            'assignmentCount',
            'value',
        ):
            assert result[key] == case[key]
    for bad in ('invalid', '', None):
        with pytest.raises(ValueError):
            exact_paired_sign_flip([], bad)


def test_directional_sign_flips_against_cartesian_product_oracle():
    from itertools import product

    for length in range(1, 5):
        for differences in product(range(-2, 3), repeat=length):
            observed = sum(differences)
            outcomes = [
                sum(sign * difference for sign, difference in zip(signs, differences, strict=True))
                for signs in product((-1, 1), repeat=length)
            ]
            for alternative, expected in (
                ('greater', sum(value >= observed for value in outcomes)),
                ('less', sum(value <= observed for value in outcomes)),
            ):
                result = exact_paired_sign_flip(list(differences), alternative)
                assert result['extremeCount'] == expected
                assert result['assignmentCount'] == len(outcomes)
