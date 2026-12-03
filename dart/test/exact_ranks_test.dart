import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('exact integer ranks use shared vectors', () {
    final cases = jsonDecode(
      File('test/exact-ranks.json').readAsStringSync(),
    ) as List<dynamic>;
    for (final item in cases) {
      final x = (item['x'] as List<dynamic>).cast<String?>();
      final y = (item['y'] as List<dynamic>).cast<String?>();
      for (final entry in [
        (spearmanExactIntegers, 'spearman'),
        (kendallExactIntegers, 'kendall'),
      ]) {
        final value = entry.$1(x, y)['value'];
        final expected = item[entry.$2];
        expect(
          value,
          expected == null ? null : closeTo(expected as num, 1e-14),
        );
      }
    }
    for (final invalid in ['01', '-0', '+1', '1\n', '']) {
      expect(
        () => spearmanExactIntegers([invalid], ['1']),
        throwsArgumentError,
      );
    }
  });
}
