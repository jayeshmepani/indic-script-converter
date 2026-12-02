import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('ROUGE-N uses shared vectors', () {
    final cases = jsonDecode(File('test/rouge-n.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      expect(
          rougeN(
              (entry['candidate'] as List<dynamic>).cast<String>(),
              (entry['reference'] as List<dynamic>).cast<String>(),
              entry['n'] as int),
          entry['result']);
    }
    expect(() => rougeN([], [], 0), throwsRangeError);
  });
}
