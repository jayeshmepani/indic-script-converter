import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Honoré R shared examples', () {
    final data = File('test/honore.json').readAsStringSync();
    final cases = jsonDecode(data) as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final tokens = (entry['tokens'] as List<dynamic>).cast<String>();
      final result = honoreR(tokens);
      final expected = entry['expected'] as num?;
      expect(result['tokenCount'], entry['n']);
      expect(result['typeCount'], entry['v']);
      expect(result['hapaxCount'], entry['v1']);
      final kind = expected == null ? 'unavailable' : 'observed';
      expect(result['kind'], kind);
      if (expected == null) {
        expect(result['value'], isNull);
      } else {
        expect(result['value'], closeTo(expected, 1e-12));
      }
    }
  });
}
