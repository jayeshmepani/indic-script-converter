import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Bland–Altman uses shared vectors', () {
    final cases = jsonDecode(File('test/bland-altman.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final x = (entry['x'] as List<dynamic>).cast<num?>();
      final y = (entry['y'] as List<dynamic>).cast<num?>();
      final result = blandAltman(x, y);
      expect(result['excludedItems'], entry['excluded']);
      expect(result['points'], entry['points']);
      final value = entry['value'];
      if (value == null) {
        expect(result['value'], null);
      } else {
        final expected = value as Map<String, dynamic>;
        final actual = result['value']! as Map<String, double?>;
        for (final field in expected.entries) {
          expect(actual[field.key], closeTo(field.value as num, 1e-14),
              reason: entry['name'] as String);
        }
      }
    }
  });
  test('Bland–Altman rejects invalid observations', () {
    expect(() => blandAltman([1], []), throwsArgumentError);
    expect(() => blandAltman([double.infinity], [1]), throwsArgumentError);
  });
}
