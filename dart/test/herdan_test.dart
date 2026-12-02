import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Herdan C shared examples', () {
    final cases =
        jsonDecode(File('test/herdan.json').readAsStringSync()) as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final result = herdanC((entry['tokens'] as List<dynamic>).cast<String>());
      expect(result['tokenCount'], entry['n']);
      expect(result['typeCount'], entry['v']);
      expect(
        result['kind'],
        entry['expected'] == null ? 'unavailable' : 'observed',
      );
      if (entry['expected'] == null) {
        expect(result['value'], isNull);
      } else {
        expect(
          result['value'],
          closeTo((entry['expected'] as num).toDouble(), 1e-14),
        );
      }
    }
  });
}
