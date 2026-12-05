import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('weighted aggregation uses shared vectors', () {
    final cases =
        jsonDecode(File('test/weighted-aggregation.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final features =
          (entry['features'] as List<dynamic>).cast<Map<String, Object?>>();
      final constraints =
          (entry['mandatoryConstraints'] as List<dynamic>).cast<String>();
      expect(
          aggregateFeatureUtilities(features,
              mandatoryConstraints: constraints),
          entry['expected'],
          reason: entry['name'] as String);
    }
  });

  test('weighted aggregation rejects invalid inputs', () {
    for (final feature in <Map<String, Object?>>[
      {'kind': 'observed', 'weight': -1, 'value': 0.5},
      {'kind': 'observed', 'weight': 1, 'value': true},
      {'kind': 'observed', 'weight': 1, 'value': double.nan},
      {'kind': 'unavailable', 'weight': 1, 'value': 0},
      {'kind': 'uncertain', 'weight': 1},
    ]) {
      expect(() => aggregateFeatureUtilities([feature]), throwsArgumentError);
    }
    expect(
        () => aggregateFeatureUtilities([], mandatoryConstraints: ['invalid']),
        throwsArgumentError);
  });
}
