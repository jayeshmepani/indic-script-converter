import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('NDCG shared examples', () {
    final data = File('test/ndcg.json').readAsStringSync();
    final cases = jsonDecode(data) as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final values = (entry['judgments'] as List<dynamic>).cast<int?>();
      final result = ndcgAtK(values, entry['k'] as int);
      expect(result['kind'], entry['kind']);
      expect(result['reason'], entry['reason']);
      for (final key in ['dcg', 'idealDcg', 'value']) {
        final expected = entry[key] as num?;
        if (expected == null) {
          expect(result[key], isNull);
        } else {
          final tolerance = 1e-14 * (expected.abs() > 1 ? expected.abs() : 1);
          expect(result[key], closeTo(expected, tolerance));
        }
      }
    }
    expect(() => ndcgAtK([1], 0), throwsRangeError);
  });
}
