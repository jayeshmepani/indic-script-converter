import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('n-gram novelty uses shared vectors', () {
    final cases = jsonDecode(File('test/ngram-novelty.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final result = ngramNovelty(
          (entry['generated'] as List<dynamic>).cast<String>(),
          (entry['reference'] as List<dynamic>).cast<String>(),
          entry['n'] as int);
      for (final key in [
        'n',
        'kind',
        'numerator',
        'denominator',
        'referenceNgramCount',
        'value',
        'reason'
      ]) {
        expect(result[key], entry[key]);
      }
      expect(result['unit'], 'caller-supplied string');
    }
    expect(() => ngramNovelty(['a'], ['a'], 0), throwsRangeError);
    expect(
        () => ngramNovelty(['a'], ['a'], 9007199254740992), throwsRangeError);
  });
}
