import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('adjacent cohesion shared examples', () {
    final data = File('test/cohesion.json').readAsStringSync();
    final cases = jsonDecode(data) as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final vectors = <List<num>>[];
      for (final vector in entry['vectors'] as List<dynamic>) {
        vectors.add((vector as List<dynamic>).cast<num>());
      }
      final result = adjacentCohesion(vectors);
      expect(result['kind'], entry['kind']);
      expect(result['reason'], entry['reason']);
      expect(result['denominator'], entry['denominator']);
      for (final key in ['value', 'numerator']) {
        final value = entry[key] as num?;
        if (value == null) {
          expect(result[key], isNull);
        } else {
          expect(result[key], closeTo(value, 1e-14));
        }
      }
    }
    final mismatch = <List<num>>[];
    mismatch.add([1]);
    mismatch.add([1, 2]);
    expect(() => adjacentCohesion(mismatch), throwsArgumentError);
  });
}
