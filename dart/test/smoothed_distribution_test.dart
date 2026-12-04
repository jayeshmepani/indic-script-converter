import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('smoothed distribution shared cases', () {
    final cases =
        jsonDecode(File('test/smoothed-distribution.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = smoothedDistribution(
          (c['weights'] as List<dynamic>).cast<num>(), c['alpha'] as num);
      expect(r['kind'], c['kind']);
      expect(r['reason'], c['reason']);
      expect(r['underflowIndices'], c['underflow']);
      final values = r['probabilities']! as List<double?>;
      for (var i = 0; i < values.length; i++) {
        final v = c['prob'][i];
        if (v == null) {
          expect(values[i], isNull);
        } else if ((v as num) < 1e-300) {
          expect(values[i], v);
        } else {
          expect(values[i], closeTo(v, 1e-12));
        }
      }
    }
    expect(() => smoothedDistribution([-1], 0), throwsArgumentError);
    expect(() => smoothedDistribution([1], -1), throwsArgumentError);
  });
}
