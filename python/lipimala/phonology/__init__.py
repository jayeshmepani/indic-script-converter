"""Explicit phone-sequence algorithms; no pronunciation inference."""

from .edit_distance import weighted_phone_edit_distance

__all__ = ['weighted_phone_edit_distance']
