import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Fleiss kappa uses shared vectors', () {
    final cases = jsonDecode(File('test/fleiss-kappa.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final counts = (entry['counts'] as List<dynamic>)
          .map((row) => (row as List<dynamic>).cast<int>())
          .toList();
      final result = fleissKappa(counts);
      expect(result['kind'], entry['kind'], reason: entry['name'] as String);
      expect(result['ratingsPerItem'], entry['ratings']);
      for (final key in ['itemAgreements', 'categoryProportions']) {
        final actual = result[key]! as List<double>;
        final expected = (entry[key] as List<dynamic>).cast<num>();
        expect(actual.length, expected.length);
        for (var i = 0; i < actual.length; i++) {
          expect(actual[i], closeTo(expected[i], 1e-14));
        }
      }
      for (final pair in [
        ['value', 'value'],
        ['observedAgreement', 'observed'],
        ['expectedAgreement', 'expected']
      ]) {
        final expected = entry[pair[1]];
        expect(
            result[pair[0]], expected is num ? closeTo(expected, 1e-14) : null);
      }
    }
  });
  test('Fleiss rejects invalid counts', () {
    for (final counts in <List<List<int>>>[
      [[]],
      [
        [2],
        [1]
      ],
      [
        [1, -1]
      ],
      [
        [9007199254740991, 1]
      ]
    ]) {
      expect(() => fleissKappa(counts), throwsArgumentError);
    }
  });
}
