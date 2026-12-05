"""Exercise fixture consistency verification against controlled copies."""

import json
from pathlib import Path
import tempfile
import unittest

from verify_shared_fixtures import LEGACY_FIXTURES, PORT_DIRS, verify


class FixtureConsistencyTest(unittest.TestCase):
    def setUp(self):
        self.tempdir = tempfile.TemporaryDirectory()
        self.addCleanup(self.tempdir.cleanup)
        self.root = Path(self.tempdir.name)
        shared = self.root / 'shared/tests/fixtures/metrics'
        shared.mkdir(parents=True)
        (shared / 'sample.json').write_text('{"value": 1, "ok": true}', encoding='utf-8')
        for port in PORT_DIRS:
            path = self.root / port
            path.mkdir(parents=True)
            (path / 'sample.json').write_text('{"ok":true,"value":1}', encoding='utf-8')
            for name in LEGACY_FIXTURES:
                (path / name).write_text(json.dumps([1, 2]), encoding='utf-8')

    def test_equivalent_formatting_is_accepted(self):
        self.assertEqual(verify(self.root), [])

    def test_changed_or_missing_copies_are_reported(self):
        (self.root / 'dart/test/sample.json').write_text('{"value":1,"ok":1}', encoding='utf-8')
        (self.root / 'php/tests/entropy-parity.txt').unlink()
        errors = verify(self.root)
        self.assertTrue(any('dart/test/sample.json' in error for error in errors))
        self.assertTrue(any('php/tests/entropy-parity.txt' in error for error in errors))

    def test_invalid_json_and_absent_canonical_are_reported(self):
        (self.root / 'javascript/tests/sample.json').write_text('{"x":1,"x":2}', encoding='utf-8')
        self.assertTrue(any('Duplicate JSON key' in error for error in verify(self.root)))
        (self.root / 'shared/tests/fixtures/metrics/sample.json').unlink()
        self.assertTrue(any('No canonical metric fixtures' in error for error in verify(self.root)))

    def test_unit_fixture_drift_is_reported(self):
        units = self.root / 'shared/tests/fixtures/units'
        units.mkdir(parents=True)
        (units / 'units.json').write_text('[1, 2]', encoding='utf-8')
        for port in PORT_DIRS:
            (self.root / port / 'units.json').write_text('[1, 2]', encoding='utf-8')
        self.assertEqual(verify(self.root), [])
        (self.root / 'dart/test/units.json').write_text('[1, 3]', encoding='utf-8')
        self.assertTrue(any('dart/test/units.json' in error for error in verify(self.root)))


if __name__ == '__main__':
    unittest.main()
