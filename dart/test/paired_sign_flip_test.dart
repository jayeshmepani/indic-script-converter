import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('exact paired sign flips use shared cases', () {
    final cases =
        jsonDecode(File('test/paired-sign-flip.json').readAsStringSync())
            as List<dynamic>;
    for (final item in cases) {
      final c = item as Map<String, dynamic>;
      final r =
          exactPairedSignFlip((c['differences'] as List<dynamic>).cast<int>());
      for (final key in [
        'kind',
        'observedSum',
        'extremeCount',
        'assignmentCount',
        'value'
      ]) {
        expect(r[key], c[key]);
      }
    }
    expect(
        () => exactPairedSignFlip(List<int>.filled(21, 0)), throwsRangeError);
    expect(() => exactPairedSignFlip([9007199254740991, 1]), throwsRangeError);
    expect(() => exactPairedSignFlip([9007199254740992]), throwsRangeError);
  });
  test('directional exact sign flips use shared cases', () {
    final cases = jsonDecode(
            File('test/paired-sign-flip-alternatives.json').readAsStringSync())
        as List<dynamic>;
    for (final item in cases) {
      final c = item as Map<String, dynamic>;
      final r = exactPairedSignFlip(
          (c['differences'] as List<dynamic>).cast<int>(),
          c['inputAlternative'] as String);
      for (final key in [
        'kind',
        'alternative',
        'observedSum',
        'extremeCount',
        'assignmentCount',
        'value'
      ]) {
        expect(r[key], c[key]);
      }
    }
    expect(() => exactPairedSignFlip([], 'invalid'), throwsArgumentError);
  });
}
