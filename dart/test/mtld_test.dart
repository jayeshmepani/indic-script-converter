import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('MTLD shared examples', () {
    final data = File('test/mtld.json').readAsStringSync();
    final cases = jsonDecode(data) as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final result = mtld((entry['tokens'] as List<dynamic>).cast<String>());
      expect(result['kind'], entry['kind']);
      expect(result['forwardCompleteFactors'], entry['fc']);
      expect(result['reverseCompleteFactors'], entry['rc']);
      final keys = <String, String>{
        'forwardPartialFactor': 'fp',
        'reversePartialFactor': 'rp',
        'forwardValue': 'fv',
        'reverseValue': 'rv',
        'value': 'value',
      };
      for (final key in keys.keys) {
        final expected = entry[keys[key]] as num?;
        if (expected == null) {
          expect(result[key], isNull);
        } else {
          expect(result[key], closeTo(expected, 1e-12));
        }
      }
    }
  });
}
