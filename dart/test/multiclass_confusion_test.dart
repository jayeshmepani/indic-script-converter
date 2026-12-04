import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('multiclass confusion shared cases', () {
    final cases =
        jsonDecode(File('test/multiclass-confusion.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final matrix = (c['matrix'] as List<dynamic>)
          .map((r) => (r as List<dynamic>).cast<int>())
          .toList();
      final r = multiclassConfusionMetrics(matrix);
      expect(r['totalCount'], c['total']);
      expect(r['correctCount'], c['correct']);
      final classes = r['classes']! as List<Map<String, Object?>>;
      final expected = c['classes'] as List<dynamic>;
      expect(classes.length, expected.length);
      for (var i = 0; i < classes.length; i++) {
        for (final key in (expected[i] as Map<String, dynamic>).keys) {
          final v = expected[i][key];
          if (v == null) {
            expect(classes[i][key], isNull);
          } else {
            expect(classes[i][key]! as num, closeTo(v as num, 1e-12));
          }
        }
      }
      for (final key in ['micro', 'macro']) {
        final actual = (r['${key}F1']! as Map<String, Object?>)['value'];
        final v = c[key];
        if (v == null) {
          expect(actual, isNull);
        } else {
          expect(actual! as num, closeTo(v as num, 1e-12));
        }
      }
    }
    expect(
        () => multiclassConfusionMetrics([
              [1, 2]
            ]),
        throwsArgumentError);
    expect(
        () => multiclassConfusionMetrics([
              [-1]
            ]),
        throwsRangeError);
  });
}
