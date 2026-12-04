import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('corpus BLEU shared vectors', () {
    final cases = jsonDecode(
      File('test/corpus-bleu.json').readAsStringSync(),
    ) as List<dynamic>;
    for (final entry in cases) {
      final c = entry as Map<String, dynamic>;
      final candidates = (c['candidates'] as List<dynamic>)
          .map((x) => (x as List<dynamic>).cast<String>())
          .toList();
      final refs = (c['references'] as List<dynamic>)
          .map(
            (x) => (x as List<dynamic>)
                .map((r) => (r as List<dynamic>).cast<String>())
                .toList(),
          )
          .toList();
      final result = corpusBleu(candidates, refs, c['maxOrder'] as int);
      for (final key in ['kind', 'candidateLength', 'referenceLength']) {
        expect(result[key], c[key], reason: c['name'] as String);
      }
      for (final key in ['value', 'brevityPenalty']) {
        if (c[key] == null) {
          expect(result[key], isNull);
        } else {
          expect(result[key], closeTo((c[key] as num).toDouble(), 1e-14));
        }
      }
      final orders = result['orders'] as List<Map<String, Object>>?;
      expect(orders?.map((x) => x['numerator']).toList(), c['numerators']);
      expect(orders?.map((x) => x['denominator']).toList(), c['denominators']);
    }
    expect(
      () => corpusBleu(
        [
          ['a'],
        ],
        [[]],
        1,
      ),
      throwsArgumentError,
    );
    expect(() => corpusBleu([], [], 0), throwsRangeError);
  });
}
