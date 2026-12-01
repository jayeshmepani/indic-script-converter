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
    expect(inspectUnicodeScalars('a\u0304॑\u{E0001}')['scalars'],
        <int>[0x61, 0x304, 0x951, 0xE0001]);
    for (final value in [0xD800, 0xDFFF]) {
      final text = String.fromCharCode(value);
      expect(inspectUnicodeScalars(text), <String, Object?>{
        'original': text,
        'scalarStatus': 'unavailable',
        'scalarCount': null,
        'scalars': null,
      });
    }
  });
}
