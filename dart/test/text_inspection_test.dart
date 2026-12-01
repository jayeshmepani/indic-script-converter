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
    expect(inspectGraphemes('🇮' * 2049)['count'], 1025);
  });

  test('type-token ratio and entropy preserve the supplied tokens', () {
    final tokens = ['राम', 'राम', 'कृष्ण', 'શિવ'];
    expect(inspectTokenStatistics(tokens), <String, Object?>{
      'original': tokens,
      'tokenCount': 4,
      'typeCount': 3,
      'status': 'observed',
      'typeTokenRatio': 0.75,
      'entropyBits': 1.5,
      'hapaxCount': 2,
      'dislegomenaCount': 1,
      'hapaxTypeRatio': 2 / 3,
      'hapaxTokenRatio': 0.5,
      'dislegomenaTypeRatio': 1 / 3,
      'yuleK': 1250.0,
      'simpsonConcentration': 1 / 6,
      'simpsonDiversity': 1 - 1 / 6,
    });
    expect(inspectTokenStatistics([]), <String, Object?>{
      'original': <String>[],
      'tokenCount': 0,
      'typeCount': 0,
      'status': 'unavailable',
      'typeTokenRatio': null,
      'entropyBits': null,
      'hapaxCount': 0,
      'dislegomenaCount': 0,
      'hapaxTypeRatio': null,
      'hapaxTokenRatio': null,
      'dislegomenaTypeRatio': null,
      'yuleK': null,
      'simpsonConcentration': null,
      'simpsonDiversity': null,
    });
    expect(
      inspectTokenStatistics([
        'a',
        'b',
        'b',
        'c',
        'c',
        'c',
        'c',
      ])['entropyBits'],
      1.3787834934861753,
    );
    expect(inspectTokenStatistics(['a'])['simpsonConcentration'], isNull);
  });
  test('entropy matches cross-runtime binary64 vectors', () {
    final cases = jsonDecode(
      File('test/entropy-parity.txt').readAsStringSync(),
    ) as List<dynamic>;
    for (final item in cases) {
      final values = item as List<dynamic>;
      final a = values[0] as int;
      final b = values[1] as int;
      final expected = values[2] as num;
      final tokens = [
        ...List<String>.filled(a, 'a'),
        ...List<String>.filled(b, 'b'),
      ];
      expect(
        inspectTokenStatistics(tokens)['entropyBits'],
        expected.toDouble(),
      );
    }
    expect(cases.length, 144);
  });
  test('moving average TTR uses exact token windows', () {
    final tokens = ['rain', 'rain', 'falls', 'softly'];
    expect(inspectMovingAverageTtr(tokens, 2), <String, Object?>{
      'original': tokens,
      'windowSize': 2,
      'windowCount': 3,
      'status': 'observed',
      'movingAverageTtr': 5 / 6,
    });
    expect(inspectMovingAverageTtr(tokens, 1)['movingAverageTtr'], 1);
    expect(inspectMovingAverageTtr(tokens, 4)['movingAverageTtr'], 0.75);
    expect(inspectMovingAverageTtr(tokens, 5)['status'], 'unavailable');
    expect(() => inspectMovingAverageTtr(tokens, 0), throwsRangeError);
  });
}
