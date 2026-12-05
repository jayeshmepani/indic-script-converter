import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('p-value adjustments use shared vectors', () {
    final cases =
        jsonDecode(File('test/multiple-testing.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final values = (entry['values'] as List<dynamic>).cast<num>();
      final result = adjustPValues(values, entry['method'] as String);
      expect(result['familySize'], values.length);
      if (entry['expected'] == null) {
        expect(result['kind'], 'unavailable');
        expect(result['value'], null);
      } else {
        final expected = (entry['expected'] as List<dynamic>).cast<num>();
        final actual = result['value']! as List<double>;
        for (var i = 0; i < actual.length; i++) {
          expect(actual[i], closeTo(expected[i], 1e-14));
        }
      }
    }
    for (final bad in [-0.1, 1.1, double.nan, double.infinity]) {
      expect(() => adjustPValues([bad], 'bonferroni'), throwsRangeError);
    }
    expect(() => adjustPValues([0.5], 'unknown'), throwsArgumentError);
  });
}
