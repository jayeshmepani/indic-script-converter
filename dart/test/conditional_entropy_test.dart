import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('conditional entropy shared cases', () {
    final cases =
        jsonDecode(File('test/conditional-entropy.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final counts = (c['counts'] as List<dynamic>)
          .map((r) => (r as List<dynamic>).cast<int>())
          .toList();
      final result = conditionalEntropy(counts);
      expect(result['rowTotals'], c['rows']);
      if (c['value'] == null) {
        expect(result['value'], isNull);
      } else {
        expect(result['value']! as num, closeTo(c['value'] as num, 1e-12));
      }
    }
    expect(
        () => conditionalEntropy([
              [1],
              [1, 2]
            ]),
        throwsRangeError);
    expect(
        () => conditionalEntropy([
              [-1]
            ]),
        throwsRangeError);
    expect(
        () => conditionalEntropy([
              [9007199254740991, 1]
            ]),
        throwsRangeError);
  });
}
