import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('inspects original Unicode scalar values', () {
    expect(inspectUnicodeScalars('कि𑬀'), <String, Object>{
      'original': 'कि𑬀',
      'scalarStatus': 'observed',
      'scalarCount': 3,
      'scalars': <int>[0x915, 0x93F, 0x11B00],
    });
    expect(inspectUnicodeScalars('')['scalarCount'], 0);
    expect(inspectUnicodeScalars('a\u0304॑\u{E0001}')['scalars'], <int>[
      0x61,
      0x304,
      0x951,
      0xE0001,
    ]);
    for (final value in [0xD800, 0xDFFF]) {
      final text = String.fromCharCode(value);
      expect(inspectUnicodeScalars(text), <String, Object?>{
        'original': text,
        'scalarStatus': 'unavailable',
        'scalarCount': null,
        'scalars': null,
      });
      expect(inspectGraphemes(text), <String, Object?>{
        'original': text,
        'status': 'unavailable',
        'count': null,
        'boundaries': null,
        'clusters': null,
      });
    }
  });

  test('Unicode 18 extended grapheme break conformance', () {
    final cases = jsonDecode(
      File('test/grapheme-break-test.txt').readAsStringSync(),
    ) as List<dynamic>;
    for (final item in cases) {
      final pair = item as List<dynamic>;
      final scalars = (pair[0] as List<dynamic>).cast<int>();
      final expected = (pair[1] as List<dynamic>).cast<int>();
      final text = String.fromCharCodes(scalars);
      final result = inspectGraphemes(text);
      expect(result['boundaries'], expected);
      expect((result['clusters']! as List<String>).join(), text);
    }
    expect(cases.length, 853);
  });
}
