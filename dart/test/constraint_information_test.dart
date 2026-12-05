import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('constraint information shared cases', () {
    final cases =
        jsonDecode(File('test/constraint-information.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = constraintInformation(c['valid'] as int, c['total'] as int);
      expect(r['feasibility'], c['feasibility']);
      if (c['value'] == null) {
        expect(r['value'], isNull);
      } else if (c['value'] == 0) {
        expect(r['value'], 0);
      } else {
        expect((r['value']! as num) / (c['value'] as num), closeTo(1, 1e-12));
      }
    }
    expect(() => constraintInformation(1, 0), throwsRangeError);
    expect(() => constraintInformation(-1, 1), throwsRangeError);
  });
}
