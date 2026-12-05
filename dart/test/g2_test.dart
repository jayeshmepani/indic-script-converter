import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('G² shared tables and invalid counts', () {
    final cases =
        jsonDecode(File('test/g2.json').readAsStringSync()) as List<dynamic>;
    for (final c in cases) {
      final cells = (c['counts'] as List<dynamic>).cast<int>();
      final r = likelihoodRatioG2(cells[0], cells[1], cells[2], cells[3]);
      if (c['value'] == null) {
        expect(r['value'], isNull);
      } else {
        final v = (c['value'] as num).toDouble();
        expect(r['value']! as num, closeTo(v, math.max(1e-20, v.abs() * 1e-10)),
            reason: c['name'] as String);
      }
      expect(r['degenerate'], c['degenerate']);
      expect(r['observed'], [cells.sublist(0, 2), cells.sublist(2)]);
    }
    for (final c in <List<int>>[
      [-1, 0, 0, 0],
      [9007199254740992, 0, 0, 0],
      [9007199254740991, 1, 0, 0]
    ]) {
      expect(() => likelihoodRatioG2(c[0], c[1], c[2], c[3]), throwsRangeError);
    }
  });
}
