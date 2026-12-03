import 'pmi.dart';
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

/// Undirected degree and count-weighted degree; self-loops contribute twice.
Map<String, Object?> cooccurrenceDegrees(List<String> units, int window) {
  final graph = cooccurrenceGraph(units, window);
  final graphNodes = graph['nodes']! as List<Map<String, Object>>;
  final edges = graph['edges']! as List<Map<String, int>>;
  final nodes = graphNodes
      .map((n) => <String, int>{
            'id': n['id']! as int,
            'degree': 0,
            'weightedDegree': 0
          })
      .toList();
  const limit = 9007199254740991;
  for (final edge in edges) {
    for (final index in [edge['source']!, edge['target']!]) {
      final stat = nodes[index];
      if (stat['degree'] == limit ||
          stat['weightedDegree']! > limit - edge['count']!) {
        throw RangeError('Degree exceeds the safe integer limit');
      }
      stat['degree'] = stat['degree']! + 1;
      stat['weightedDegree'] = stat['weightedDegree']! + edge['count']!;
    }
  }
  return {
    'kind': 'observed',
    'graph': graph,
    'nodes': nodes,
    'selfLoopContribution': 2
  };
}

/// Unweighted local clustering over distinct neighbors, excluding self-loops.
Map<String, Object?> cooccurrenceClustering(List<String> units, int window) {
  final graph = cooccurrenceGraph(units, window);
  final graphNodes = graph['nodes']! as List<Map<String, Object>>;
  final edges = graph['edges']! as List<Map<String, int>>;
  final neighbors = List.generate(graphNodes.length, (_) => <int>{});
  for (final edge in edges) {
    final a = edge['source']!;
    final b = edge['target']!;
    if (a != b) {
      neighbors[a].add(b);
      neighbors[b].add(a);
    }
  }
  final nodes = <Map<String, Object?>>[];
  for (var id = 0; id < neighbors.length; id++) {
    final list = neighbors[id].toList();
    final degree = list.length;
    final left = degree.isEven ? degree ~/ 2 : degree;
    final right = degree.isEven ? degree - 1 : (degree - 1) ~/ 2;
    if (degree >= 2 && left > 9007199254740991 ~/ right) {
      throw RangeError('Neighbor-pair count exceeds the safe integer limit');
    }
    final possible = degree >= 2 ? left * right : 0;
    var closed = 0;
    for (var i = 0; i < degree; i++) {
      for (var j = i + 1; j < degree; j++) {
        if (neighbors[list[i]].contains(list[j])) closed++;
      }
    }
    nodes.add({
      'id': id,
      'kind': possible > 0 ? 'observed' : 'unavailable',
      'value': possible > 0 ? closed / possible : null,
      'reason': possible > 0 ? null : 'Fewer than two distinct neighbors',
      'neighborCount': degree,
      'closedPairs': closed,
      'possiblePairs': possible
    });
  }
  return {
    'kind': 'observed',
    'graph': graph,
    'nodes': nodes,
    'weighting': 'unweighted',
    'selfLoops': 'excluded'
  };
}

/// PMI over both orientations of each position pair; self-loops are doubled.
Map<String, Object?> cooccurrencePmi(List<String> units, int window) {
  final report = cooccurrenceDegrees(units, window);
  final graph = report['graph']! as Map<String, Object?>;
  final pairs = graph['totalPairs']! as int;
  if (pairs > 9007199254740991 ~/ 2) {
    throw RangeError('Oriented pair count exceeds the safe integer limit');
  }
  final total = 2 * pairs;
  final nodes = report['nodes']! as List<Map<String, int>>;
  final graphEdges = graph['edges']! as List<Map<String, int>>;
  final edges = <Map<String, Object?>>[];
  for (final edge in graphEdges) {
    final a = edge['source']!;
    final b = edge['target']!;
    final count = edge['count']!;
    final joint = count * (a == b ? 2 : 1);
    final pmi = pointwiseMutualInformation(
        joint, nodes[a]['weightedDegree']!, nodes[b]['weightedDegree']!, total);
    edges.add({'source': a, 'target': b, 'pairCount': count, 'pmi': pmi});
  }
  return {
    'kind': total > 0 ? 'observed' : 'unavailable',
    'reason': total > 0 ? null : 'No co-occurrence pairs',
    'graph': graph,
    'sampleCount': total,
    'orientation': 'both directions',
    'edges': edges
  };
}

/// Count-weighted undirected modularity for an explicit node partition.
Map<String, Object?> cooccurrenceModularity(
    List<String> units, int window, List<int> labels) {
  final report = cooccurrenceDegrees(units, window);
  final graph = report['graph']! as Map<String, Object?>;
  final graphNodes = graph['nodes']! as List<Map<String, Object>>;
  if (labels.length != graphNodes.length) {
    throw ArgumentError('One community label is required for each node');
  }
  if (labels.any((x) => x < 0 || x > 9007199254740991)) {
    throw RangeError('Community labels must be nonnegative safe integers');
  }
  final m = graph['totalPairs']! as int;
  if (m > 9007199254740991 ~/ 2) {
    throw RangeError('Twice the graph weight exceeds the safe integer limit');
  }
  final stats = report['nodes']! as List<Map<String, int>>;
  final groups = <Map<String, Object?>>[];
  final indices = <int, int>{};
  for (var i = 0; i < labels.length; i++) {
    final label = labels[i];
    if (!indices.containsKey(label)) {
      indices[label] = groups.length;
      groups.add({
        'label': label,
        'nodeCount': 0,
        'internalWeight': 0,
        'weightedDegree': 0,
        'contribution': null
      });
    }
    final group = groups[indices[label]!];
    group['nodeCount'] = (group['nodeCount']! as int) + 1;
    group['weightedDegree'] =
        (group['weightedDegree']! as int) + stats[i]['weightedDegree']!;
  }
  final edges = graph['edges']! as List<Map<String, int>>;
  for (final edge in edges) {
    final a = edge['source']!;
    final b = edge['target']!;
    if (labels[a] == labels[b]) {
      final group = groups[indices[labels[a]]!];
      group['internalWeight'] =
          (group['internalWeight']! as int) + edge['count']!;
    }
  }
  double? value;
  if (m > 0) {
    var sum = 0.0;
    for (final group in groups) {
      final degree = group['weightedDegree']! as int;
      final internal = group['internalWeight']! as int;
      final fraction = degree / (2 * m);
      final term = internal / m - fraction * fraction;
      group['contribution'] = term;
      sum += term;
    }
    value = sum;
  }
  return {
    'kind': m > 0 ? 'observed' : 'unavailable',
    'value': value,
    'reason': m > 0 ? null : 'Graph has no edge weight',
    'graph': graph,
    'totalEdgeWeight': m,
    'communities': groups,
    'selfLoopDegreeContribution': 2
  };
}

/// Deterministic one-level positive modularity moves; aggregation is excluded.
(List<int>, int, int, bool) _weightedLocalMove(
    int n, List<Map<String, int>> edges, int m, int maxPasses) {
  final labels = List<int>.generate(n, (i) => i);
  final degrees = List<int>.filled(n, 0);
  for (final edge in edges) {
    degrees[edge['source']!] += edge['count']!;
    degrees[edge['target']!] += edge['count']!;
  }
  final volumes = List<int>.of(degrees);
  final adjacency = List.generate(n, (_) => <(int, int)>[]);
  for (final edge in edges) {
    final a = edge['source']!;
    final b = edge['target']!;
    final w = edge['count']!;
    if (a != b) {
      adjacency[a].add((b, w));
      adjacency[b].add((a, w));
    }
  }
  var passes = 0;
  var moves = 0;
  var converged = m == 0;
  while (m > 0 && passes < maxPasses) {
    var moved = false;
    for (var node = 0; node < n; node++) {
      final source = labels[node];
      final weights = <int, int>{};
      for (final (neighbor, weight) in adjacency[node]) {
        final target = labels[neighbor];
        weights[target] = (weights[target] ?? 0) + weight;
      }
      final own = weights[source] ?? 0;
      var best = source;
      var bestGain = 0;
      final candidates = weights.keys.toList()..sort();
      for (final target in candidates) {
        if (target == source) continue;
        final gain = 2 * m * (weights[target]! - own) -
            degrees[node] * (volumes[target] - volumes[source] + degrees[node]);
        if (gain > bestGain) {
          best = target;
          bestGain = gain;
        }
      }
      if (best != source) {
        if (moves == 9007199254740991) {
          throw RangeError('Move count exceeds the safe integer limit');
        }
        labels[node] = best;
        volumes[source] -= degrees[node];
        volumes[best] += degrees[node];
        moves++;
        moved = true;
      }
    }
    passes++;
    if (!moved) {
      converged = true;
      break;
    }
  }
  return (labels, passes, moves, converged);
}

Map<String, Object?> cooccurrenceLocalMove(
    List<String> units, int window, int maxPasses) {
  if (maxPasses <= 0 || maxPasses > 9007199254740991) {
    throw RangeError('max_passes must be a positive safe integer');
  }
  final report = cooccurrenceDegrees(units, window);
  final graph = report['graph']! as Map<String, Object?>;
  final m = graph['totalPairs']! as int;
  if (m > 33554431) {
    throw RangeError('Graph edge weight exceeds the exact-gain limit');
  }
  final n = (graph['nodes']! as List<Map<String, Object>>).length;
  final initial = m > 0
      ? cooccurrenceModularity(
          units, window, List<int>.generate(n, (i) => i))['value']
      : null;
  final (labels, passes, moves, converged) = _weightedLocalMove(
      n, graph['edges']! as List<Map<String, int>>, m, maxPasses);
  final finalScore =
      m > 0 ? cooccurrenceModularity(units, window, labels)['value'] : null;
  return {
    'kind': m > 0 ? 'observed' : 'unavailable',
    'reason': m > 0 ? null : 'Graph has no edge weight',
    'graph': graph,
    'partition': labels,
    'passes': passes,
    'moveCount': moves,
    'converged': converged,
    'maxPasses': maxPasses,
    'initialModularity': initial,
    'finalModularity': finalScore,
    'maxTotalEdgeWeight': 33554431,
    'phase': 'local move only'
  };
}

/// Contract a supplied partition; edge weights and loops are retained.
Map<String, Object?> cooccurrenceAggregate(
    List<String> units, int window, List<int> labels) {
  final scored = cooccurrenceModularity(units, window, labels);
  final graph = scored['graph']! as Map<String, Object?>;
  final graphNodes = graph['nodes']! as List<Map<String, Object>>;
  final graphEdges = graph['edges']! as List<Map<String, int>>;
  final mapping = <int, int>{};
  final nodes = <Map<String, Object>>[];
  final nodeToAggregate = <int>[];
  for (var original = 0; original < labels.length; original++) {
    final label = labels[original];
    if (!mapping.containsKey(label)) {
      mapping[label] = nodes.length;
      nodes.add({
        'id': nodes.length,
        'label': label,
        'memberNodeIds': <int>[],
        'tokenCount': 0
      });
    }
    final index = mapping[label]!;
    nodeToAggregate.add(index);
    (nodes[index]['memberNodeIds']! as List<int>).add(original);
    nodes[index]['tokenCount'] = (nodes[index]['tokenCount']! as int) +
        (graphNodes[original]['count']! as int);
  }
  final edgeIds = <(int, int), int>{};
  final edges = <Map<String, int>>[];
  for (final edge in graphEdges) {
    final a = nodeToAggregate[edge['source']!];
    final b = nodeToAggregate[edge['target']!];
    final low = math.min(a, b);
    final high = math.max(a, b);
    final key = (low, high);
    if (!edgeIds.containsKey(key)) {
      edgeIds[key] = edges.length;
      edges.add({'source': low, 'target': high, 'count': 0});
    }
    final aggregate = edges[edgeIds[key]!];
    aggregate['count'] = aggregate['count']! + edge['count']!;
  }
  return {
    'kind': 'observed',
    'graph': graph,
    'nodes': nodes,
    'edges': edges,
    'nodeToAggregate': nodeToAggregate,
    'totalPairs': graph['totalPairs'],
    'partitionModularity': scored['value'],
    'directed': false
  };
}

Map<String, Object?> cooccurrenceLouvain(
    List<String> units, int window, int maxPasses, int maxLevels) {
  if (maxPasses <= 0 ||
      maxPasses > 9007199254740991 ||
      maxLevels <= 0 ||
      maxLevels > 9007199254740991) {
    throw RangeError('Limits must be positive safe integers');
  }
  final graph = cooccurrenceGraph(units, window);
  final m = graph['totalPairs']! as int;
  if (m > 33554431) {
    throw RangeError('Graph edge weight exceeds the exact-gain limit');
  }
  var n = (graph['nodes']! as List<Map<String, Object>>).length;
  var partition = List<int>.generate(n, (i) => i);
  var edges = graph['edges']! as List<Map<String, int>>;
  final initial =
      m > 0 ? cooccurrenceModularity(units, window, partition)['value'] : null;
  final levels = <Map<String, Object>>[];
  var converged = m == 0;
  for (var level = 0; m > 0 && level < maxLevels; level++) {
    final (labels, passes, moves, done) =
        _weightedLocalMove(n, edges, m, maxPasses);
    final ids = <int, int>{};
    final mapping = labels
        .map((label) => ids.putIfAbsent(label, () => ids.length))
        .toList();
    final groups = ids.length;
    levels.add({
      'nodeCount': n,
      'edgeCount': edges.length,
      'passes': passes,
      'moveCount': moves,
      'converged': done,
      'communityCount': groups,
      'nodeToCommunity': mapping
    });
    partition = partition.map((i) => mapping[i]).toList();
    if (!done) break;
    if (groups == n) {
      converged = true;
      break;
    }
    final merged = <(int, int), Map<String, int>>{};
    for (final edge in edges) {
      final x = mapping[edge['source']!];
      final y = mapping[edge['target']!];
      final a = x < y ? x : y;
      final b = x < y ? y : x;
      final key = (a, b);
      final item =
          merged.putIfAbsent(key, () => {'source': a, 'target': b, 'count': 0});
      item['count'] = item['count']! + edge['count']!;
    }
    edges = merged.values.toList();
    n = groups;
  }
  final finalScore =
      m > 0 ? cooccurrenceModularity(units, window, partition)['value'] : null;
  return {
    'kind': m > 0 ? 'observed' : 'unavailable',
    'reason': m > 0 ? null : 'Graph has no edge weight',
    'graph': graph,
    'partition': partition,
    'levels': levels,
    'converged': converged,
    'maxPasses': maxPasses,
    'maxLevels': maxLevels,
    'initialModularity': initial,
    'finalModularity': finalScore,
    'maxTotalEdgeWeight': 33554431,
    'phase': 'multilevel'
  };
}
