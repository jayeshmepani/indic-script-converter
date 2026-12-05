import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('reference min/max uses shared vectors', () {
    final cases =
        jsonDecode(File('test/reference-min-max.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      expect(
        referenceMinMax(entry['input'] as num, entry['minimum'] as num,
            entry['maximum'] as num),
        entry['expected'],
        reason: entry['name'] as String,
      );
    }
  });

  test('reference min/max rejects invalid bounds and values', () {
    expect(() => referenceMinMax(1, 2, 0), throwsArgumentError);
    expect(() => referenceMinMax(1, double.nan, 2), throwsArgumentError);
    expect(() => referenceMinMax(1, 0, double.infinity), throwsArgumentError);
  });
}
