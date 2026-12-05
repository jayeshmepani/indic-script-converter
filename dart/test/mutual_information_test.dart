import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('mutual information shared cases', () {
    final cases =
        jsonDecode(File('test/mutual-information.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final counts = (c['counts'] as List<dynamic>)
          .map((r) => (r as List<dynamic>).cast<int>())
          .toList();
      final result = mutualInformation(counts);
      expect(result['rowTotals'], c['rows']);
      expect(result['columnTotals'], c['columns']);
      expect(result['kind'], c['value'] == null ? 'unavailable' : 'observed');
      if (c['value'] == null) {
        expect(result['value'], isNull);
      } else {
        expect(result['value']! as num, closeTo(c['value'] as num, 1e-12));
      }
    }
    expect(
        () => mutualInformation([
              [1],
              [1, 2]
            ]),
        throwsRangeError);
    expect(
        () => mutualInformation([
              [-1]
            ]),
        throwsRangeError);
    expect(
        () => mutualInformation([
              [9007199254740991, 1]
            ]),
        throwsRangeError);
  });
}
