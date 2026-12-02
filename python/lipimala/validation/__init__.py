"""Result semantics for quantitative and linguistic analysis."""

from .accuracy import binary_classification_metrics, boundary_metrics
from .semantics import not_applicable, observed, unavailable, uncertain

__all__ = [
    'binary_classification_metrics',
    'boundary_metrics',
    'not_applicable',
    'observed',
    'unavailable',
    'uncertain',
]
