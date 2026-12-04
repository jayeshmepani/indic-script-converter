import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Burrows delta shared cases', () {
    final cases = jsonDecode(File('test/burrows-delta.json').readAsStringSync())
        as List<dynamic>;
    for (final c in cases) {
      final r = burrowsDelta((c['left'] as List<dynamic>).cast<num>(),
          (c['right'] as List<dynamic>).cast<num>());
      if (c['value'] == null) {
        expect(r['value'], isNull);
        expect(r['reason'], c['reason']);
      } else if (c['value'] == 0 || (c['value'] as num) < 1e-300) {
        expect(r['value'], c['value']);
      } else {
        expect((r['value']! as num) / (c['value'] as num), closeTo(1, 1e-12));
      }
    }
    expect(() => burrowsDelta([1], []), throwsArgumentError);
    expect(() => burrowsDelta([double.infinity], [1]), throwsArgumentError);
  });
}
