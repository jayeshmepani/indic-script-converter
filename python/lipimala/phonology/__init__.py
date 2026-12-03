"""Explicit phone-sequence algorithms; no pronunciation inference."""

from .edit_distance import compare_phone_candidates, weighted_phone_edit_distance

__all__ = ['compare_phone_candidates', 'weighted_phone_edit_distance']
