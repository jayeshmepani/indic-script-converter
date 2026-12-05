import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Self-BLEU shared cases', () {
    final cases = jsonDecode(File('test/self-bleu.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final c = item as Map<String, dynamic>;
      final segments = (c['segments'] as List<dynamic>)
          .map((x) => (x as List<dynamic>).cast<String>())
          .toList();
      final result = selfBleu(segments, c['maxOrder'] as int);
      expect(result['kind'], c['kind']);
      expect(result['evaluatedCount'], c['evaluatedCount']);
      if (c['value'] == null) {
        expect(result['value'], isNull);
      } else {
        expect(result['value'], closeTo((c['value'] as num).toDouble(), 1e-14));
      }
      final scores = result['scores']! as List<Map<String, Object?>>;
      final expected = c['individual'] as List<dynamic>;
      expect(scores.length, expected.length);
      for (var i = 0; i < scores.length; i++) {
        if (expected[i] == null) {
          expect(scores[i]['value'], isNull);
        } else {
          expect(scores[i]['value'],
              closeTo((expected[i] as num).toDouble(), 1e-14));
        }
      }
    }
    expect(() => selfBleu([], 0), throwsRangeError);
  });
}
