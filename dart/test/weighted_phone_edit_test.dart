import 'dart:convert';
import 'dart:io';

import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('weighted phone edit uses shared vectors', () {
    final cases = jsonDecode(
      File('test/weighted-phone-edit.json').readAsStringSync(),
    ) as List<dynamic>;
    for (final c in cases) {
      final source = (c['source'] as List<dynamic>).cast<String>();
      final target = (c['target'] as List<dynamic>).cast<String>();
      final subs = (c['subs'] as List<dynamic>)
          .map((v) => (v as List<dynamic>).cast<Object?>())
          .toList();
      final r = weightedPhoneEditDistance(
        source,
        target,
        c['ins'] as num,
        c['del'] as num,
        subs,
        c['threshold'] as num,
      );
      expect(r['cost'], c['cost'], reason: c['name'] as String);
      expect(r['normalizedCost'], c['normalized']);
      expect(r['withinThreshold'], c['within']);
      expect(r['trace'], c['trace']);
    }
    expect(
      () => weightedPhoneEditDistance([''], [], 1, 1, [], 0),
      throwsArgumentError,
    );
    expect(
      () => weightedPhoneEditDistance([], [], -1, 1, [], 0),
      throwsArgumentError,
    );
    expect(
      () => weightedPhoneEditDistance(
          [],
          [],
          1,
          1,
          [
            ['a', 'a', 0],
          ],
          0),
      throwsArgumentError,
    );
  });
  test('candidate-template minima use shared cases', () {
    final cases = jsonDecode(
      File('test/phone-candidates.json').readAsStringSync(),
    ) as List<dynamic>;
    for (final c in cases) {
      List<List<String>> seqs(List<dynamic> xs) =>
          xs.map((x) => (x as List<dynamic>).cast<String>()).toList();
      final subs = (c['subs'] as List<dynamic>)
          .map((x) => (x as List<dynamic>).cast<Object?>())
          .toList();
      final r = comparePhoneCandidates(
        seqs(c['candidates'] as List<dynamic>),
        seqs(c['templates'] as List<dynamic>),
        1,
        1,
        subs,
        0,
      );
      final rows = r['candidates']! as List<dynamic>;
      expect(r['kind'], c['kind'], reason: c['name'] as String);
      expect((r['decision'] as Map?)?['value'], c['decision']);
      expect(rows.map((x) => x['templateIndex']).toList(), c['indices']);
      expect(rows.map((x) => x['result']['cost']).toList(), c['costs']);
    }
  });
}
