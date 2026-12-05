#!/usr/bin/env python3
"""Check that shared analysis fixture copies have identical JSON values."""

from __future__ import annotations

import json
from pathlib import Path
import sys

PORT_DIRS = ('python/tests', 'javascript/tests', 'dart/test', 'php/tests')
LEGACY_FIXTURES = ('entropy-parity.txt', 'grapheme-break-test.txt')


def _reject_constant(value: str) -> None:
    raise ValueError(f'Non-standard JSON number: {value}')


def _object_without_duplicates(pairs: list[tuple[str, object]]) -> dict:
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f'Duplicate JSON key: {key}')
        result[key] = value
    return result


def _read_json(path: Path) -> str:
    value = json.loads(
        path.read_text(encoding='utf-8'),
        parse_constant=_reject_constant,
        object_pairs_hook=_object_without_duplicates,
    )
    # Canonical JSON comparison distinguishes booleans, integers, and floats,
    # while ignoring object-key ordering, Unicode escapes, and whitespace.
    return json.dumps(value, ensure_ascii=True, sort_keys=True, separators=(',', ':'), allow_nan=False)


def verify(root: Path) -> list[str]:
    """Return all missing, invalid, or mismatched fixture descriptions."""
    errors = []
    canonical_dir = root / 'shared/tests/fixtures/metrics'
    canonical_files = sorted(canonical_dir.glob('*.json'))
    if not canonical_files:
        errors.append(f'No canonical metric fixtures found in {canonical_dir}')

    groups = [(path, path.name) for path in canonical_files]
    unit_dir = root / 'shared/tests/fixtures/units'
    groups.extend((path, path.name) for path in sorted(unit_dir.glob('*.json')))
    groups.extend((root / PORT_DIRS[0] / name, name) for name in LEGACY_FIXTURES)
    for canonical, name in groups:
        try:
            expected = _read_json(canonical)
        except (OSError, UnicodeError, ValueError) as exc:
            errors.append(f'Invalid or missing canonical fixture {canonical}: {exc}')
            continue
        for port in PORT_DIRS:
            candidate = root / port / name
            try:
                actual = _read_json(candidate)
            except (OSError, UnicodeError, ValueError) as exc:
                errors.append(f'Invalid or missing fixture {candidate}: {exc}')
                continue
            if actual != expected:
                errors.append(f'Fixture mismatch: {candidate} differs from {canonical}')
    return errors


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    errors = verify(root)
    if errors:
        for error in errors:
            print(error, file=sys.stderr)
        return 1
    print('Analysis fixture copies match across all four ports.')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
