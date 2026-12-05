import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('paired rank-biserial shared cases', () {
    final cases =
        jsonDecode(File('test/paired-rank-biserial.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final c = item as Map<String, dynamic>;
      final r =
          pairedRankBiserial((c['differences'] as List<dynamic>).cast<int>());
      for (final entry in c.entries) {
        if (entry.key != 'differences') {
          expect(r[entry.key], entry.value);
        }
      }
    }
    expect(() => pairedRankBiserial([9007199254740992]), throwsRangeError);
  });
}
