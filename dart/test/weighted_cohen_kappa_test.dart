import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('weighted Cohen kappa uses shared vectors', () {
    final cases =
        jsonDecode(File('test/weighted-cohen-kappa.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final a = (entry['raterA'] as List<dynamic>).cast<String?>();
      final b = (entry['raterB'] as List<dynamic>).cast<String?>();
      final order = (entry['order'] as List<dynamic>).cast<String>();
      final weighting = entry['weighting'] as String;
      final result = weightedCohenKappa(a, b, order, weighting);
      for (final field in (entry['expected'] as Map<String, dynamic>).entries) {
        final expected = field.value;
        expect(result[field.key],
            expected is num ? closeTo(expected, 1e-14) : expected,
            reason: entry['name'] as String);
      }
      expect(result['categoryOrder'], order);
      expect(result['weighting'], weighting);
      expect((result['nominal']! as Map<String, Object?>)['evaluatedItems'],
          entry['evaluatedItems']);
    }
  });

  test('weighted Cohen kappa rejects invalid scales', () {
    expect(
        () =>
            weightedCohenKappa(['unknown'], ['low'], ['low', 'high'], 'linear'),
        throwsArgumentError);
    expect(() => weightedCohenKappa([], [], ['low', 'low'], 'linear'),
        throwsArgumentError);
    expect(() => weightedCohenKappa([], [], ['low', 'high'], 'other'),
        throwsArgumentError);
  });
}
