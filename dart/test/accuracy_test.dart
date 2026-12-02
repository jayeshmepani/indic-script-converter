import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('binary classification uses shared vectors', () {
    final cases =
        jsonDecode(File('test/binary-classification.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      expect(
          binaryClassificationMetrics(
              (entry['expected'] as List<dynamic>).cast<bool?>(),
              (entry['predicted'] as List<dynamic>).cast<bool?>()),
          entry['result']);
    }
    expect(() => binaryClassificationMetrics([true], []), throwsArgumentError);
  });
}
