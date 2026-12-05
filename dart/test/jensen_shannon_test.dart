import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('Jensen–Shannon divergence shared cases', () {
    final cases =
        jsonDecode(File('test/jensen-shannon.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = jensenShannonDivergence((c['p'] as List<dynamic>).cast<int>(),
          (c['q'] as List<dynamic>).cast<int>());
      expect(r['kind'], c['value'] == null ? 'unavailable' : 'observed');
      if (c['value'] == null) {
        expect(r['value'], isNull);
      } else {
        expect(r['value']! as num, closeTo(c['value'] as num, 1e-12));
      }
    }
    expect(() => jensenShannonDivergence([1], [1, 2]), throwsRangeError);
    expect(() => jensenShannonDivergence([-1], [1]), throwsRangeError);
    expect(() => jensenShannonDivergence([9007199254740991], [1]),
        throwsRangeError);
  });
}
