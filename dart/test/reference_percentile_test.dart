import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('reference percentile clipping uses shared vectors', () {
    final cases =
        jsonDecode(File('test/reference-percentile.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = referencePercentileClip(
          c['input'] as num,
          (c['reference'] as List<dynamic>).cast<num>(),
          c['lower'] as num,
          c['upper'] as num);
      expect([r['referenceMinimum'], r['referenceMaximum']], c['bounds']);
      expect(r['value'], c['value']);
      expect(r['clipped'], c['clipped']);
      expect(r['quantileMethod'], 'type-7-linear');
    }
    expect(() => referencePercentileClip(1, [], .1, .9), throwsArgumentError);
    expect(() => referencePercentileClip(1, [1], .9, .1), throwsArgumentError);
  });
}
