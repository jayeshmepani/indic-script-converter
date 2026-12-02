import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('exact pattern matching uses shared vectors', () {
    final cases =
        jsonDecode(File('test/exact-pattern-match.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      expect(
          exactPatternMatch(
              (entry['reference'] as List<dynamic>).cast<String?>(),
              (entry['predicted'] as List<dynamic>).cast<String?>()),
          entry['result']);
    }
    expect(() => exactPatternMatch(['a'], []), throwsArgumentError);
  });
}
