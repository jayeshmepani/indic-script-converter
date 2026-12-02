import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('candidate decisions use shared vectors', () {
    final cases =
        jsonDecode(File('test/candidate-decision.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      expect(candidateDecision((entry['costs'] as List<dynamic>).cast<num>()),
          entry['result']);
    }
    for (final bad in [-0.1, double.nan, double.infinity]) {
      expect(() => candidateDecision([bad]), throwsRangeError);
    }
  });
}
