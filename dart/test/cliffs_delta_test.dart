import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Cliff delta shared cases', () {
    final cases = jsonDecode(File('test/cliffs-delta.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final c = item as Map<String, dynamic>;
      final r = cliffsDelta((c['first'] as List<dynamic>).cast<int>(),
          (c['second'] as List<dynamic>).cast<int>());
      for (final entry in c.entries) {
        if (entry.key != 'first' && entry.key != 'second') {
          expect(r[entry.key], entry.value);
        }
      }
    }
    expect(() => cliffsDelta([9007199254740992], []), throwsRangeError);
  });
}
