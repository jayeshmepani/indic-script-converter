"""Result semantics for quantitative and linguistic analysis."""

from .accuracy import binary_classification_metrics
from .semantics import not_applicable, observed, unavailable, uncertain

__all__ = [
    'binary_classification_metrics',
    'not_applicable',
    'observed',
    'unavailable',
    'uncertain',
]
