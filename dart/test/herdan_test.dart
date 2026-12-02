import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Herdan C shared examples', () {
    final cases = jsonDecode(File('test/herdan.json').readAsStringSync()) as List;
    for (final item in cases) {
      final result = herdanC((item['tokens'] as List).cast<String>());
      expect(result['tokenCount'], item['n']);
      expect(result['typeCount'], item['v']);
      expect(result['kind'], item['expected'] == null ? 'unavailable' : 'observed');
      if (item['expected'] == null) {
        expect(result['value'], isNull);
      } else {
        expect(result['value'], closeTo((item['expected'] as num).toDouble(), 1e-14));
      }
    }
  });
}
