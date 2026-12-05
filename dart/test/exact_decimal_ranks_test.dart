import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('exact decimal ranks use shared vectors', () {
    final cases =
        jsonDecode(File('test/exact-decimal-ranks.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final x = (c['x'] as List<dynamic>).cast<String?>();
      final y = (c['y'] as List<dynamic>).cast<String?>();
      for (final entry in [
        (spearmanExactDecimals, 'spearman'),
        (kendallExactDecimals, 'kendall')
      ]) {
        final value = entry.$1(x, y)['value'];
        final expected = c[entry.$2];
        expect(
            value, expected == null ? null : closeTo(expected as num, 1e-14));
      }
    }
    for (final v in ['01', '+1', '.1', '1.', '1e2', '1\n', '']) {
      expect(() => spearmanExactDecimals([v], ['1']), throwsArgumentError);
    }
  });
}
