import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('PMI shared cases and invalid tables', () {
    final cases =
        jsonDecode(File('test/pmi.json').readAsStringSync()) as List<dynamic>;
    for (final c in cases) {
      final r = pointwiseMutualInformation(
          c['joint'] as int, c['x'] as int, c['y'] as int, c['total'] as int);
      if (c['value'] == null) {
        expect(r['value'], isNull);
      } else {
        expect(r['value']! as num, closeTo(c['value'] as num, 1e-12));
      }
      expect(r['jointCount'], c['joint']);
      expect(r['smoothing'], 'none');
    }
    for (final c in <List<int>>[
      [2, 1, 2, 3],
      [0, 8, 8, 10],
      [-1, 1, 1, 2],
      [0, 0, 0, 9007199254740992]
    ]) {
      expect(() => pointwiseMutualInformation(c[0], c[1], c[2], c[3]),
          throwsRangeError);
    }
  });
}
