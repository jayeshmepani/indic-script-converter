import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Spearman rho uses shared vectors', () {
    final cases = jsonDecode(File('test/spearman-rho.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final x = (entry['x'] as List<dynamic>).cast<num?>();
      final y = (entry['y'] as List<dynamic>).cast<num?>();
      final result = spearmanRho(x, y);
      expect(result['ranksX'], entry['ranksX']);
      expect(result['ranksY'], entry['ranksY']);
      expect(result['excludedItems'], entry['excluded']);
      final actual = result['value'];
      expect(actual == null || ((actual as num) >= -1 && actual <= 1), isTrue);
      final value = entry['value'];
      expect(result['value'], value is num ? closeTo(value, 1e-14) : null,
          reason: entry['name'] as String);
    }
  });
  test('Spearman rejects invalid observations', () {
    expect(() => spearmanRho([1], []), throwsArgumentError);
    expect(() => spearmanRho([double.infinity], [1]), throwsArgumentError);
  });
}
