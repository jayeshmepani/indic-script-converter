import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('state transition entropy shared cases', () {
    final cases = jsonDecode(
            File('test/state-transition-entropy.json').readAsStringSync())
        as List<dynamic>;
    for (final c in cases) {
      final r = transitionEntropyFromStates(
          (c['units'] as List<dynamic>).cast<String>());
      expect(r['states'], c['states']);
      expect(r['edges'], c['edges']);
      if (c['value'] == null) {
        expect(r['value'], isNull);
      } else {
        expect(r['value']! as num, closeTo(c['value'] as num, 1e-12));
      }
    }
    expect(() => transitionEntropyFromStates(['\ud800']), throwsArgumentError);
  });
}
