import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('cosine shared examples', () {
    final data = File('test/cosine.json').readAsStringSync();
    final cases = jsonDecode(data) as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final left = (entry['left'] as List<dynamic>).cast<num>();
      final right = (entry['right'] as List<dynamic>).cast<num>();
      final result = cosineSimilarity(left, right);
      final value = entry['value'] as num?;
      expect(result['dimension'], left.length);
      if (value == null) {
        expect(result['kind'], 'unavailable');
        expect(result['value'], isNull);
      } else {
        expect(result['kind'], 'observed');
        expect(result['value'], closeTo(value, 1e-14));
      }
    }
    expect(() => cosineSimilarity([1], []), throwsArgumentError);
    expect(() => cosineSimilarity([double.infinity], [1]), throwsArgumentError);
  });
}
