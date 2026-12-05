import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('boundary metrics use shared vectors', () {
    final cases =
        jsonDecode(File('test/boundary-metrics.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      expect(
          boundaryMetrics((entry['reference'] as List<dynamic>).cast<int>(),
              (entry['predicted'] as List<dynamic>).cast<int>()),
          entry['result']);
    }
    expect(() => boundaryMetrics([1, 1], []), throwsArgumentError);
    expect(() => boundaryMetrics([-1], []), throwsRangeError);
    expect(() => boundaryMetrics([9007199254740992], []), throwsRangeError);
  });
}
