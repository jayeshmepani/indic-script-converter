import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('reference z-score uses shared vectors', () {
    final cases = jsonDecode(
      File('test/reference-z-score.json').readAsStringSync(),
    ) as List<dynamic>;
    for (final item in cases) {
      final c = item as Map<String, dynamic>;
      final result = referenceZScore(
        c['value'] as num,
        c['mean'] as num,
        c['sd'] as num,
      );
      if (c['expected'] == null) {
        expect(result['kind'], 'unavailable');
        expect(result['value'], null);
      } else {
        expect(result['kind'], 'observed');
        expect(result['value']! as num, closeTo(c['expected'] as num, 1e-14));
      }
    }
    expect(() => referenceZScore(double.nan, 0, 1), throwsArgumentError);
    expect(() => referenceZScore(double.infinity, 0, 1), throwsArgumentError);
    expect(() => referenceZScore(1, 0, -1), throwsArgumentError);
  });
}
