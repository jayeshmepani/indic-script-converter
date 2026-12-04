import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('weighted vector means shared cases', () {
    final cases =
        jsonDecode(File('test/weighted-mean-vector.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final vectors = (c['vectors'] as List<dynamic>)
          .map((row) => (row as List<dynamic>).cast<num>())
          .toList();
      final r = weightedMeanVector(
          vectors, (c['weights'] as List<dynamic>).cast<num>());
      expect(r['reason'], c['reason']);
      if (c['value'] == null) {
        expect(r['value'], isNull);
      } else {
        final result = r['value']! as List<double>;
        final expected = c['value'] as List<dynamic>;
        for (var i = 0; i < result.length; i++) {
          final x = expected[i] as num;
          if (x == 0) {
            expect(result[i], 0);
          } else {
            expect((result[i] / x - 1).abs(), lessThan(1e-12));
          }
        }
      }
    }
    expect(
        () => weightedMeanVector([
              [1]
            ], []),
        throwsArgumentError);
    expect(
        () => weightedMeanVector([
              [1],
              [1, 2]
            ], [
              1,
              1
            ]),
        throwsArgumentError);
    expect(
        () => weightedMeanVector([
              [1]
            ], [
              -1
            ]),
        throwsArgumentError);
  });
}
