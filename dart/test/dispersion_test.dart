import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('length dispersion uses shared vectors', () {
    final cases = jsonDecode(File('test/dispersion.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final entry = item as Map<String, dynamic>;
      final lengths = (entry['lengths'] as List<dynamic>).cast<int>();
      final result = lengthDispersion(lengths);
      expect(result['kind'], entry['kind']);
      expect(result['count'], lengths.length);
      for (final key in [
        'mean',
        'median',
        'variance',
        'standardDeviation',
        'coefficientOfVariation',
        'histogramEntropyBits',
        'cvReason'
      ]) {
        if (entry[key] is num) {
          expect(result[key], closeTo(entry[key] as num, 1e-14));
        } else {
          expect(result[key], entry[key]);
        }
      }
    }
    expect(() => lengthDispersion([-1]), throwsRangeError);
    expect(() => lengthDispersion([9007199254740992]), throwsRangeError);
  });
}
