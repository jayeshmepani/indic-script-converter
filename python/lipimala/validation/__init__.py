"""Result semantics for quantitative and linguistic analysis."""

from .accuracy import (
    binary_classification_metrics,
    boundary_metrics,
    brier_score,
    exact_pattern_match,
)
from .multiple_testing import adjust_p_values
from .semantics import not_applicable, observed, unavailable, uncertain

__all__ = [
    'adjust_p_values',
    'binary_classification_metrics',
    'boundary_metrics',
    'brier_score',
    'exact_pattern_match',
    'not_applicable',
    'observed',
    'unavailable',
    'uncertain',
]
