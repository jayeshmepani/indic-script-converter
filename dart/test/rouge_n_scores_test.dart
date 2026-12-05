import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('ROUGE-N scores use shared vectors', () {
    final cases =
        jsonDecode(File('test/rouge-n-scores.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      expect(
          rougeNScores(
              (entry['candidate'] as List<dynamic>).cast<String>(),
              (entry['reference'] as List<dynamic>).cast<String>(),
              entry['n'] as int),
          entry['result']);
    }
    expect(() => rougeNScores([], [], 0), throwsRangeError);
  });
}
