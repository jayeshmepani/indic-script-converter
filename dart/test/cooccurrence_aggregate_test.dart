import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('partition contraction shared cases', () {
    final cases =
        jsonDecode(File('test/cooccurrence-aggregate.json').readAsStringSync())
            as List<dynamic>;
    for (final c in cases) {
      final r = cooccurrenceAggregate(
          (c['units'] as List<dynamic>).cast<String>(),
          c['window'] as int,
          (c['labels'] as List<dynamic>).cast<int>());
      final nodes = r['nodes']! as List<Map<String, Object>>;
      final edges = r['edges']! as List<Map<String, int>>;
      expect(
          nodes
              .map((n) => [n['label'], n['memberNodeIds'], n['tokenCount']])
              .toList(),
          c['nodes']);
      expect(edges.map((e) => [e['source'], e['target'], e['count']]).toList(),
          c['edges']);
      expect(r['nodeToAggregate'], c['mapping']);
      expect(r['totalPairs'], c['total']);
      if (c['modularity'] == null) {
        expect(r['partitionModularity'], isNull);
      } else {
        expect(r['partitionModularity']! as num,
            closeTo(c['modularity'] as num, 1e-12));
      }
    }
    expect(
        () => cooccurrenceAggregate(['a', 'b'], 1, [0]), throwsArgumentError);
  });
}
