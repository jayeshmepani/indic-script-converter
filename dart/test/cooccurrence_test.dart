import 'dart:convert';
import 'dart:io';
import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('shared undirected window cases', () {
    final cases = jsonDecode(File('test/cooccurrence.json').readAsStringSync())
        as List<dynamic>;
    for (final c in cases) {
      final units = (c['units'] as List<dynamic>).cast<String>();
      final r = cooccurrenceGraph(units, c['window'] as int);
      final nodes = r['nodes']! as List<Map<String, Object>>;
      final edges = r['edges']! as List<Map<String, int>>;
      expect(nodes.map((n) => [n['unit'], n['count']]).toList(), c['nodes'],
          reason: c['name'] as String);
      expect(edges.map((e) => [e['source'], e['target'], e['count']]).toList(),
          c['edges']);
      expect(r['totalPairs'], c['total']);
      expect(r['directed'], false);
      final d = cooccurrenceDegrees(units, c['window'] as int);
      final ns = d['nodes']! as List<Map<String, int>>;
      expect(ns.map((n) => [n['degree'], n['weightedDegree']]).toList(),
          c['degrees']);
      expect(d['graph'], r);
      expect(d['selfLoopContribution'], 2);
    }
    expect(() => cooccurrenceGraph([String.fromCharCode(0xd800)], 1),
        throwsArgumentError);
    for (final w in <int>[0, -1, 9007199254740992]) {
      expect(() => cooccurrenceGraph([], w), throwsRangeError);
    }
  });
}
