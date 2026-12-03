import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('deterministic local move shared cases and invalid limits', () {
    final cases =
        jsonDecode(File('test/cooccurrence-local-move.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = cooccurrenceLocalMove(
          (c['units'] as List<dynamic>).cast<String>(),
          c['window'] as int,
          c['maxPasses'] as int);
      expect(r['partition'], c['partition']);
      expect([r['passes'], r['moveCount'], r['converged']],
          [c['passes'], c['moves'], c['converged']]);
      for (final key in ['initialModularity', 'finalModularity']) {
        if (c[key] == null) {
          expect(r[key], isNull);
        } else {
          expect(r[key]! as num, closeTo(c[key] as num, 1e-12));
        }
      }
      expect(r['phase'], 'local move only');
    }
    for (final limit in <int>[0, -1, 9007199254740992]) {
      expect(() => cooccurrenceLocalMove([], 1, limit), throwsRangeError);
    }
  });
}
