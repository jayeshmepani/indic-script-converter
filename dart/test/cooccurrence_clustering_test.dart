import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('unweighted clustering shared cases', () {
    final cases =
        jsonDecode(File('test/cooccurrence-clustering.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = cooccurrenceClustering(
          (c['units'] as List<dynamic>).cast<String>(), c['window'] as int);
      final nodes = r['nodes']! as List<Map<String, Object?>>;
      expect(nodes.map((n) => n['neighborCount']).toList(), c['neighbors']);
      expect(nodes.map((n) => n['closedPairs']).toList(), c['closed']);
      expect(nodes.map((n) => n['possiblePairs']).toList(), c['possible']);
      expect(nodes.map((n) => n['value']).toList(), c['values']);
      expect(r['weighting'], 'unweighted');
      expect(r['selfLoops'], 'excluded');
    }
  });
}
