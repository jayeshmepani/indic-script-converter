import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('jackknife ROUGE-N uses shared vectors', () {
    final cases =
        jsonDecode(File('test/rouge-n-jackknife.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final refs = (entry['references'] as List<dynamic>)
          .map((x) => (x as List<dynamic>).cast<String>())
          .toList();
      expect(
          rougeNJackknifeRecall(
              (entry['candidate'] as List<dynamic>).cast<String>(),
              refs,
              entry['n'] as int),
          entry['result']);
    }
    expect(() => rougeNJackknifeRecall([], [], 0), throwsRangeError);
  });
}
