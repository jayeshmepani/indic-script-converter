import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('HD-D shared examples', () {
    final data = File('test/hdd.json').readAsStringSync();
    final cases = jsonDecode(data) as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final tokens = (entry['tokens'] as List<dynamic>).cast<String>();
      final sampleSize = entry['sampleSize'] as int;
      final result = hdD(tokens, sampleSize);
      final expected = entry['expected'] as num?;
      final value = entry['value'] as num?;
      expect(result['tokenCount'], entry['n']);
      expect(result['typeCount'], entry['v']);
      expect(result['sampleSize'], sampleSize);
      final kind = value == null ? 'unavailable' : 'observed';
      expect(result['kind'], kind);
      if (value == null) {
        expect(result['value'], isNull);
        expect(result['expectedTypes'], isNull);
      } else {
        expect(result['value'], closeTo(value, 1e-14));
        expect(result['expectedTypes'], closeTo(expected!, 1e-14));
      }
    }
    expect(() => hdD(['a'], 0), throwsRangeError);
    expect(() => hdD(['a'], 9007199254740992), throwsRangeError);
  });
}
