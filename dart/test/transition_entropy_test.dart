import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('first-order transition entropy shared cases', () {
    final cases =
        jsonDecode(File('test/transition-entropy.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final counts = (c['counts'] as List<dynamic>)
          .map((r) => (r as List<dynamic>).cast<int>())
          .toList();
      final result = transitionEntropy(counts);
      expect(result['rowTotals'], c['rows']);
      expect(result['startProportions'], c['starts']);
      expect(result['transitionProbabilities'], c['prob']);
      if (c['value'] == null) {
        expect(result['value'], isNull);
      } else {
        expect(result['value']! as num, closeTo(c['value'] as num, 1e-12));
      }
    }
    expect(
        () => transitionEntropy([
              [1, 2]
            ]),
        throwsRangeError);
    expect(
        () => transitionEntropy([
              [-1]
            ]),
        throwsRangeError);
  });
}
