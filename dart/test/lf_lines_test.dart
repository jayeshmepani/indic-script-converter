import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('LF-separated line fields shared cases', () {
    final cases = jsonDecode(File('test/lf-lines.json').readAsStringSync())
        as List<dynamic>;
    for (final c in cases) {
      final r = inspectLfLines(c['text'] as String);
      expect(r['original'], c['text']);
      expect(r['status'], 'observed');
      expect(r['lineCount'], c['lines']);
      expect(r['lfCount'], c['lf']);
      expect(r['separator'], 'U+000A');
    }
    final bad = inspectLfLines(String.fromCharCode(0xd800));
    expect(bad['status'], 'unavailable');
    expect(bad['lineCount'], isNull);
  });
}
