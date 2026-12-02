import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('constraint satisfaction uses shared vectors', () {
    final cases = jsonDecode(File('test/constraints.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final result = constraintSatisfaction(
          entry['passed'] as int, entry['tested'] as int);
      for (final key in ['kind', 'value', 'reason', 'violations']) {
        expect(result[key], entry[key]);
      }
      expect(result['numerator'], entry['passed']);
      expect(result['denominator'], entry['tested']);
      expect(result['unit'], 'constraint');
    }
    expect(() => constraintSatisfaction(-1, 1), throwsRangeError);
    expect(() => constraintSatisfaction(1, 0), throwsRangeError);
    expect(() => constraintSatisfaction(0, 9007199254740992), throwsRangeError);
  });
}
