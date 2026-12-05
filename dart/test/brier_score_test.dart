import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Brier score uses shared vectors', () {
    final cases = jsonDecode(File('test/brier-score.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final result = brierScore(
          (entry['expected'] as List<dynamic>).cast<bool?>(),
          (entry['probabilities'] as List<dynamic>).cast<num?>());
      for (final key in [
        'kind',
        'value',
        'reason',
        'numerator',
        'denominator',
        'totalItems',
        'excludedItems'
      ]) {
        expect(result[key], entry[key]);
      }
      expect(result['unit'], 'item');
    }
    for (final value in [-0.01, 1.01, double.nan, double.infinity]) {
      expect(() => brierScore([true], [value]), throwsRangeError);
    }
    expect(() => brierScore([true], []), throwsArgumentError);
  });
}
