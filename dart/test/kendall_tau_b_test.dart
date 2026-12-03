import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Kendall tau-b uses shared vectors', () {
    final cases = jsonDecode(File('test/kendall-tau-b.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final x = (entry['x'] as List<dynamic>).cast<num?>();
      final y = (entry['y'] as List<dynamic>).cast<num?>();
      final result = kendallTauB(x, y);
      expect(
          ['concordant', 'discordant', 'tiesXOnly', 'tiesYOnly', 'tiesBoth']
              .map((key) => result[key])
              .toList(),
          entry['counts']);
      expect(result['excludedItems'], entry['excluded']);
      final actual = result['value'];
      expect(actual == null || ((actual as num) >= -1 && actual <= 1), isTrue);
      final value = entry['value'];
      expect(result['value'], value is num ? closeTo(value, 1e-14) : null,
          reason: entry['name'] as String);
    }
  });
  test('Kendall rejects invalid observations', () {
    expect(() => kendallTauB([1], []), throwsArgumentError);
    expect(() => kendallTauB([double.infinity], [1]), throwsArgumentError);
  });
}
