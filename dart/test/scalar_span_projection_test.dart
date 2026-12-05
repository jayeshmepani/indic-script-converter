import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('scalar span projection uses shared cases', () {
    final cases =
        jsonDecode(File('test/scalar-span-projection.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final c = item as Map<String, dynamic>;
      final spans = (c['spans'] as List<dynamic>)
          .map((x) => (x as List<dynamic>).cast<int>())
          .toList();
      final r = projectScalarSpan(c['source'] as String, c['target'] as String,
          spans, c['start'] as int, c['end'] as int, c['direction'] as String);
      for (final key in ['kind', 'outputInterval', 'spanIndices', 'issue']) {
        expect(r[key], c[key], reason: c['name'] as String);
      }
    }
    expect(
        () => projectScalarSpan(
            'a',
            'x',
            [
              [0, 1, 0, 1]
            ],
            0,
            0),
        throwsRangeError);
    expect(
        () => projectScalarSpan(
            'a',
            'x',
            [
              [0, 1, 0, 1]
            ],
            0,
            2),
        throwsRangeError);
    expect(
        () => projectScalarSpan(
            'a',
            'x',
            [
              [0, 1, 0, 1]
            ],
            0,
            1,
            'bad'),
        throwsArgumentError);
    final r = projectScalarSpan(String.fromCharCode(0xd800), 'x', [], 0, 1);
    expect(r['kind'], 'unavailable');
  });
}
