import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('n-gram statistics use shared vectors', () {
    final cases = jsonDecode(File('test/ngrams.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final result = ngramStatistics(
          (entry['units'] as List<dynamic>).cast<String>(), entry['n'] as int);
      for (final key in [
        'n',
        'total',
        'unique',
        'kind',
        'distinctN',
        'repeatRate'
      ]) {
        expect(result[key], entry[key]);
      }
      expect(result['unit'], 'caller-supplied string');
      expect(result['reason'],
          entry['total'] == 0 ? 'No n-grams available' : null);
    }
    expect(() => ngramStatistics(['a'], 0), throwsRangeError);
    expect(() => ngramStatistics(['a'], 9007199254740992), throwsRangeError);
  });
}
