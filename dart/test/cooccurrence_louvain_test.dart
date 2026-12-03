import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('multilevel local moves and contraction shared cases', () {
    final cases =
        jsonDecode(File('test/cooccurrence-louvain.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final units = (c['units'] as List<dynamic>).cast<String>();
      final partition = (c['partition'] as List<dynamic>).cast<int>();
      final r = cooccurrenceLouvain(units, c['window'] as int,
          c['maxPasses'] as int, c['maxLevels'] as int);
      expect(r['partition'], c['partition'], reason: c['name'] as String);
      expect(r['levels'], c['levels'], reason: c['name'] as String);
      expect(r['converged'], c['converged']);
      expect(
          r['finalModularity'],
          cooccurrenceModularity(
              units, c['window'] as int, partition)['value']);
      if (r['initialModularity'] != null) {
        expect((r['finalModularity']! as num) + 1e-12,
            greaterThanOrEqualTo(r['initialModularity']! as num));
      }
    }
    expect(() => cooccurrenceLouvain(['a'], 1, 0, 1), throwsRangeError);
    expect(() => cooccurrenceLouvain(['a'], 1, 1, 0), throwsRangeError);
  });
}
