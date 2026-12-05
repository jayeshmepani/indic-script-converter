import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('precision at k uses shared vectors', () {
    final cases =
        jsonDecode(File('test/precision-at-k.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final result = precisionAtK(
          (entry['judgments'] as List<dynamic>).cast<bool?>(),
          entry['k'] as int);
      for (final key in [
        'kind',
        'value',
        'reason',
        'numerator',
        'denominator',
        'retrievedCount',
        'judgedCount'
      ]) {
        expect(result[key], entry[key]);
      }
      expect(result['unit'], 'ranked item');
    }
    expect(() => precisionAtK([true], 0), throwsRangeError);
    expect(() => precisionAtK([true], 9007199254740992), throwsRangeError);
  });
}
