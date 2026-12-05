import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Cohen kappa uses shared vectors', () {
    final cases = jsonDecode(File('test/cohen-kappa.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final a = (entry['raterA'] as List<dynamic>).cast<String?>();
      final b = (entry['raterB'] as List<dynamic>).cast<String?>();
      expect(cohenKappa(a, b), entry['expected'],
          reason: entry['name'] as String);
    }
  });

  test('Cohen kappa rejects unaligned ratings', () {
    expect(() => cohenKappa(['a'], []), throwsArgumentError);
  });
}
