"""Result semantics for quantitative and linguistic analysis."""

from .accuracy import (
    binary_classification_metrics,
    boundary_metrics,
    brier_score,
    exact_pattern_match,
    multiclass_confusion_metrics,
)
from .aggregation import aggregate_feature_utilities
from .decision import candidate_decision
from .multiple_testing import adjust_p_values, exact_paired_sign_flip
from .normalization import reference_min_max, reference_percentile_clip, reference_z_score
from .reliability import (
    bland_altman,
    cliffs_delta,
    cohen_kappa,
    fleiss_kappa,
    kendall_exact_decimals,
    kendall_exact_integers,
    kendall_tau_b,
    paired_rank_biserial,
    spearman_exact_decimals,
    spearman_exact_integers,
    spearman_rho,
    weighted_cohen_kappa,
)
from .semantics import not_applicable, observed, unavailable, uncertain

__all__ = [
    'adjust_p_values',
    'aggregate_feature_utilities',
    'binary_classification_metrics',
    'bland_altman',
    'boundary_metrics',
    'brier_score',
    'candidate_decision',
    'cliffs_delta',
    'cohen_kappa',
    'exact_paired_sign_flip',
    'exact_pattern_match',
    'fleiss_kappa',
    'kendall_exact_decimals',
    'kendall_exact_integers',
    'kendall_tau_b',
    'multiclass_confusion_metrics',
    'not_applicable',
    'observed',
    'paired_rank_biserial',
    'reference_min_max',
    'reference_percentile_clip',
    'reference_z_score',
    'spearman_exact_decimals',
    'spearman_exact_integers',
    'spearman_rho',
    'unavailable',
    'uncertain',
    'weighted_cohen_kappa',
]
