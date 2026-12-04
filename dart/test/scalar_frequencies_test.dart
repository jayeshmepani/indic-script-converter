import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('original scalar frequencies shared cases', () {
    final cases =
        jsonDecode(File('test/scalar-frequencies.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = inspectScalarFrequencies(c['text'] as String);
      expect(r['original'], c['text']);
      expect(r['status'], 'observed');
      expect(r['frequencies'], c['frequencies']);
      final frequencies = c['frequencies'] as List<dynamic>;
      expect(r['scalarCount'],
          frequencies.fold<int>(0, (n, item) => n + (item['count'] as int)));
    }
    final bad = inspectScalarFrequencies(String.fromCharCode(0xd800));
    expect(bad['status'], 'unavailable');
    expect(bad['frequencies'], isNull);
  });
}
