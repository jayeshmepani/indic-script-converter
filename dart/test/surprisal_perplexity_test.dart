import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('surprisal and perplexity shared cases', () {
    final cases =
        jsonDecode(File('test/surprisal-perplexity.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = surprisalPerplexity((c['p'] as List<dynamic>).cast<num>());
      final values = r['surprisalBits']! as List<double?>;
      for (var i = 0; i < values.length; i++) {
        if (c['s'][i] == null) {
          expect(values[i], isNull);
        } else {
          expect(values[i], closeTo(c['s'][i] as num, 1e-12));
        }
      }
      if (c['value'] == null) {
        expect(r['value'], isNull);
        expect(r['reason'], c['reason']);
      } else {
        expect((r['value']! as num) / (c['value'] as num), closeTo(1, 1e-12));
      }
    }
    for (final p in <num>[-1, 1.1, double.nan, double.infinity]) {
      expect(() => surprisalPerplexity([p]), throwsRangeError);
    }
  });
}
