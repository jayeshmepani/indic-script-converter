import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('weighted modularity shared cases and invalid labels', () {
    final cases =
        jsonDecode(File('test/cooccurrence-modularity.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = cooccurrenceModularity(
          (c['units'] as List<dynamic>).cast<String>(),
          c['window'] as int,
          (c['labels'] as List<dynamic>).cast<int>());
      if (c['value'] == null) {
        expect(r['value'], isNull);
      } else {
        expect(r['value']! as num, closeTo(c['value'] as num, 1e-12));
      }
      final groups = r['communities']! as List<Map<String, Object?>>;
      final expected = c['groups'] as List<dynamic>;
      expect(groups.length, expected.length);
      for (var i = 0; i < groups.length; i++) {
        final g = groups[i];
        final v = expected[i] as List<dynamic>;
        expect([
          g['label'],
          g['nodeCount'],
          g['internalWeight'],
          g['weightedDegree']
        ], v.sublist(0, 4));
        if (v[4] == null) {
          expect(g['contribution'], isNull);
        } else {
          expect(g['contribution']! as num, closeTo(v[4] as num, 1e-12));
        }
      }
    }
    for (final labels in <List<int>>[
      [],
      [-1, 0],
      [0, 9007199254740992]
    ]) {
      expect(() => cooccurrenceModularity(['a', 'b'], 1, labels),
          throwsArgumentError);
    }
  });
}
