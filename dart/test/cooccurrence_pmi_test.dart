import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('symmetric oriented graph PMI shared cases', () {
    final cases =
        jsonDecode(File('test/cooccurrence-pmi.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = cooccurrencePmi(
          (c['units'] as List<dynamic>).cast<String>(), c['window'] as int);
      expect(r['sampleCount'], c['sample']);
      expect(r['kind'], c['sample'] == 0 ? 'unavailable' : 'observed');
      final edges = r['edges']! as List<Map<String, Object?>>;
      final expected = c['edges'] as List<dynamic>;
      expect(edges.length, expected.length);
      for (var i = 0; i < edges.length; i++) {
        final e = edges[i];
        final v = expected[i] as List<dynamic>;
        final p = e['pmi']! as Map<String, Object?>;
        expect([e['source'], e['target'], e['pairCount']], v.sublist(0, 3));
        expect([p['jointCount'], p['xCount'], p['yCount'], p['totalCount']],
            [v[3], v[4], v[5], c['sample']]);
        expect(p['value']! as num, closeTo(v[6] as num, 1e-12));
      }
    }
  });
}
