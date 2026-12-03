import 'dart:math' as math;

import '../../text_inspection.dart';

/// Count unordered position pairs with 0 < j-i <= window.
Map<String, Object?> cooccurrenceGraph(List<String> units, int window) {
  if (units
      .any((u) => inspectUnicodeScalars(u)['scalarStatus'] != 'observed')) {
    throw ArgumentError('Tokens must contain valid Unicode scalars');
  }
  if (window <= 0 || window > 9007199254740991) {
    throw RangeError('Window must be a positive safe integer');
  }
  final nodeIds = <String, int>{};
  final nodes = <Map<String, Object>>[];
  final ids = <int>[];
  for (final token in units) {
    if (!nodeIds.containsKey(token)) {
      nodeIds[token] = nodes.length;
      nodes.add({'id': nodes.length, 'unit': token, 'count': 0});
    }
    final index = nodeIds[token]!;
    nodes[index]['count'] = (nodes[index]['count']! as int) + 1;
    ids.add(index);
  }
  final edgeIds = <(int, int), int>{};
  final edges = <Map<String, int>>[];
  var total = 0;
  for (var i = 0; i < ids.length; i++) {
    for (var j = i + 1; j < math.min(ids.length, i + window + 1); j++) {
      final low = math.min(ids[i], ids[j]);
      final high = math.max(ids[i], ids[j]);
      final key = (low, high);
      if (total == 9007199254740991) {
        throw RangeError('Pair count exceeds the safe integer limit');
      }
      if (!edgeIds.containsKey(key)) {
        edgeIds[key] = edges.length;
        edges.add({'source': low, 'target': high, 'count': 0});
      }
      final edge = edges[edgeIds[key]!];
      edge['count'] = edge['count']! + 1;
      total++;
    }
  }
  return {
    'kind': 'observed',
    'unit': 'caller-supplied string',
    'directed': false,
    'window': window,
    'tokenCount': units.length,
    'totalPairs': total,
    'nodes': nodes,
    'edges': edges
  };
}
