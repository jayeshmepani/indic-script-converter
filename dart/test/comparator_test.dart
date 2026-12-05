import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('comparator novelty shared examples', () {
    final data = File('test/comparator.json').readAsStringSync();
    final cases = jsonDecode(data) as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final target = (entry['target'] as List<dynamic>).cast<num>();
      final vectors = <List<num>>[];
      for (final v in entry['comparators'] as List<dynamic>) {
        vectors.add((v as List<dynamic>).cast<num>());
      }
      final result = comparatorNovelty(target, vectors);
      expect(result['kind'], entry['kind']);
      expect(result['reason'], entry['reason']);
      expect(result['comparatorCount'], vectors.length);
      final keys = <String, String>{
        'maximumSimilarity': 'maximum',
        'rawDistance': 'raw',
        'boundedNovelty': 'bounded',
      };
      for (final key in keys.keys) {
        final value = entry[keys[key]] as num?;
        if (value == null) {
          expect(result[key], isNull);
        } else {
          expect(result[key], closeTo(value, 1e-14));
        }
      }
    }
    final mismatch = <List<num>>[];
    mismatch.add([1, 2]);
    expect(() => comparatorNovelty([1], mismatch), throwsArgumentError);
  });
}
