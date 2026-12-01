import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('inspects original Unicode scalar values', () {
    expect(inspectUnicodeScalars('कि𑬀'), <String, Object>{
      'original': 'कि𑬀',
      'scalarCount': 3,
      'scalars': <int>[0x915, 0x93F, 0x11B00],
    });
    expect(inspectUnicodeScalars('')['scalarCount'], 0);
    expect(() => inspectUnicodeScalars(String.fromCharCode(0xD800)),
        throwsFormatException);
  });
}
