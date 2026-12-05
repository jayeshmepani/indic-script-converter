import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('scalar span partitions use shared cases', () {
    final cases =
        jsonDecode(File('test/scalar-span-partition.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final c = item as Map<String, dynamic>;
      final spans = (c['spans'] as List<dynamic>)
          .map((x) => (x as List<dynamic>).cast<int>())
          .toList();
      final r = validateScalarSpanPartition(
          c['source'] as String, c['target'] as String, spans);
      for (final key in [
        'kind',
        'valid',
        'sourceScalarCount',
        'targetScalarCount',
        'issue'
      ]) {
        expect(r[key], c[key], reason: c['name'] as String);
      }
      expect(r['source'], c['source']);
      expect(r['target'], c['target']);
    }
    expect(
        () => validateScalarSpanPartition('', '', [
              [0, 1, 0]
            ]),
        throwsArgumentError);
    expect(
        () => validateScalarSpanPartition('', '', [
              [0, -1, 0, 1]
            ]),
        throwsRangeError);
    final r = validateScalarSpanPartition(String.fromCharCode(0xd800), 'a', []);
    expect(r['kind'], 'unavailable');
    expect(r['valid'], isNull);
  });
}
