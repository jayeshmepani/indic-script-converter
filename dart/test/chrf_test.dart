import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('single-reference chrF shared cases', () {
    final cases =
        jsonDecode(File('test/chrf.json').readAsStringSync()) as List<dynamic>;
    for (final item in cases) {
      final c = item as Map<String, dynamic>;
      final result = chrf(
          (c['candidate'] as List<dynamic>).cast<String>(),
          (c['reference'] as List<dynamic>).cast<String>(),
          c['maxOrder'] as int,
          (c['beta'] as num).toDouble());
      expect(result['kind'], c['kind']);
      for (final key in ['value', 'meanPrecision', 'meanRecall']) {
        if (c[key] == null) {
          expect(result[key], isNull);
        } else {
          expect(result[key], closeTo((c[key] as num).toDouble(), 1e-14));
        }
      }
      final orders = result['orders'] as List<Map<String, Object>>?;
      expect(orders?.map((x) => x['overlap']).toList(), c['overlaps']);
    }
    for (final beta in [0.0, -1.0, double.infinity, double.nan]) {
      expect(() => chrf([], [], 1, beta), throwsArgumentError);
    }
    expect(() => chrf([], [], 0), throwsRangeError);
  });
}
