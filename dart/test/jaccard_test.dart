import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Jaccard shared vectors', () {
    final cases = jsonDecode(File('test/jaccard.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final c = item as Map<String, dynamic>;
      final result = jaccardSimilarity(
          (c['left'] as List<dynamic>).cast<String>(),
          (c['right'] as List<dynamic>).cast<String>());
      for (final key in ['kind', 'value', 'numerator', 'denominator']) {
        expect(result[key], c[key]);
      }
      expect(result['reason'],
          c['kind'] == 'unavailable' ? 'The union is empty' : null);
    }
  });
}
