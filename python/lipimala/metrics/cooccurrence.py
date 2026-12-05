"""Undirected window co-occurrence over caller-supplied string units."""

from ..text_inspection import inspect_unicode_scalars


def cooccurrence_graph(units: list[str], window: int) -> dict:
    """Count each pair of positions i < j with j - i <= window once.

    Vertex IDs follow first appearance; self-loops count position pairs, not
    individual tokens. No tokenization or Unicode normalization is performed.
    """
    if not isinstance(units, list) or any(not isinstance(u, str) for u in units):
        raise TypeError('Expected a list of strings')
    if any(inspect_unicode_scalars(u)['scalarStatus'] != 'observed' for u in units):
        raise ValueError('Tokens must contain valid Unicode scalars')
    if type(window) is not int or window <= 0 or window > 9007199254740991:
        raise ValueError('Window must be a positive safe integer')
    node_ids = {}
    nodes = []
    ids = []
    for token in units:
        if token not in node_ids:
            node_ids[token] = len(nodes)
            nodes.append({'id': len(nodes), 'unit': token, 'count': 0})
        index = node_ids[token]
        nodes[index]['count'] += 1
        ids.append(index)
    edge_ids = {}
    edges = []
    total = 0
    for i, source in enumerate(ids):
        for j in range(i + 1, min(len(ids), i + window + 1)):
            target = ids[j]
            key = (min(source, target), max(source, target))
            if total == 9007199254740991:
                raise ValueError('Pair count exceeds the safe integer limit')
            if key not in edge_ids:
                edge_ids[key] = len(edges)
                edges.append({'source': key[0], 'target': key[1], 'count': 0})
            edges[edge_ids[key]]['count'] += 1
            total += 1
    return {
        'kind': 'observed',
        'unit': 'caller-supplied string',
        'directed': False,
        'window': window,
        'tokenCount': len(units),
        'totalPairs': total,
        'nodes': nodes,
        'edges': edges,
    }


def cooccurrence_degrees(units: list[str], window: int) -> dict:
    """Report undirected degree and count-weighted degree, counting loops twice."""
    graph = cooccurrence_graph(units, window)
    stats = [{'id': node['id'], 'degree': 0, 'weightedDegree': 0} for node in graph['nodes']]
    limit = 9007199254740991
    for edge in graph['edges']:
        for index in (edge['source'], edge['target']):
            stat = stats[index]
            if stat['degree'] == limit or stat['weightedDegree'] > limit - edge['count']:
                raise ValueError('Degree exceeds the safe integer limit')
            stat['degree'] += 1
            stat['weightedDegree'] += edge['count']
    return {'kind': 'observed', 'graph': graph, 'nodes': stats, 'selfLoopContribution': 2}


def cooccurrence_clustering(units: list[str], window: int) -> dict:
    """Unweighted local clustering; self-loops are excluded from neighbors."""
    from itertools import combinations

    graph = cooccurrence_graph(units, window)
    neighbors = [set() for _ in graph['nodes']]
    for edge in graph['edges']:
        a, b = edge['source'], edge['target']
        if a != b:
            neighbors[a].add(b)
            neighbors[b].add(a)
    nodes = []
    for index, ns in enumerate(neighbors):
        degree = len(ns)
        possible = degree * (degree - 1) // 2
        if possible > 9007199254740991:
            raise ValueError('Neighbor-pair count exceeds the safe integer limit')
        closed = sum(b in neighbors[a] for a, b in combinations(ns, 2))
        nodes.append(
            {
                'id': index,
                'kind': 'observed' if possible else 'unavailable',
                'value': closed / possible if possible else None,
                'reason': None if possible else 'Fewer than two distinct neighbors',
                'neighborCount': degree,
                'closedPairs': closed,
                'possiblePairs': possible,
            }
        )
    return {
        'kind': 'observed',
        'graph': graph,
        'nodes': nodes,
        'weighting': 'unweighted',
        'selfLoops': 'excluded',
    }


def cooccurrence_pmi(units: list[str], window: int) -> dict:
    """PMI for existing edges using both orientations of each position pair.

    A self-loop contributes two identical oriented events. Missing edges are
    omitted; no smoothing, normalization or corpus boundary inference is done.
    """
    from .pmi import pointwise_mutual_information

    report = cooccurrence_degrees(units, window)
    graph = report['graph']
    pairs = graph['totalPairs']
    if pairs > 9007199254740991 // 2:
        raise ValueError('Oriented pair count exceeds the safe integer limit')
    total = 2 * pairs
    edges = []
    for edge in graph['edges']:
        a, b, count = edge['source'], edge['target'], edge['count']
        joint = count * (2 if a == b else 1)
        pmi = pointwise_mutual_information(
            joint, report['nodes'][a]['weightedDegree'], report['nodes'][b]['weightedDegree'], total
        )
        edges.append({'source': a, 'target': b, 'pairCount': count, 'pmi': pmi})
    return {
        'kind': 'observed' if total else 'unavailable',
        'reason': None if total else 'No co-occurrence pairs',
        'graph': graph,
        'sampleCount': total,
        'orientation': 'both directions',
        'edges': edges,
    }


def cooccurrence_modularity(units: list[str], window: int, labels: list[int]) -> dict:
    """Score a caller-supplied partition of the count-weighted graph.

    Labels are nonnegative safe integers in first-appearance node order. A loop
    contributes once to internal weight and twice to weighted degree. No
    communities are detected and no significance claim is made.
    """
    report = cooccurrence_degrees(units, window)
    graph = report['graph']
    if not isinstance(labels, list) or len(labels) != len(graph['nodes']):
        raise ValueError('One community label is required for each node')
    if any(type(x) is not int or x < 0 or x > 9007199254740991 for x in labels):
        raise ValueError('Community labels must be nonnegative safe integers')
    m = graph['totalPairs']
    if m > 9007199254740991 // 2:
        raise ValueError('Twice the graph weight exceeds the safe integer limit')
    groups = []
    indices = {}
    for node, label in enumerate(labels):
        if label not in indices:
            indices[label] = len(groups)
            groups.append(
                {
                    'label': label,
                    'nodeCount': 0,
                    'internalWeight': 0,
                    'weightedDegree': 0,
                    'contribution': None,
                }
            )
        group = groups[indices[label]]
        group['nodeCount'] += 1
        group['weightedDegree'] += report['nodes'][node]['weightedDegree']
    for edge in graph['edges']:
        if labels[edge['source']] == labels[edge['target']]:
            groups[indices[labels[edge['source']]]]['internalWeight'] += edge['count']
    value = None
    if m:
        value = 0.0
        for group in groups:
            term = group['internalWeight'] / m - (group['weightedDegree'] / (2 * m)) ** 2
            group['contribution'] = term
            value += term
    return {
        'kind': 'observed' if m else 'unavailable',
        'value': value,
        'reason': None if m else 'Graph has no edge weight',
        'graph': graph,
        'totalEdgeWeight': m,
        'communities': groups,
        'selfLoopDegreeContribution': 2,
    }


def _weighted_local_move(n, edges, m, max_passes):
    labels = list(range(n))
    degrees = [0] * n
    for edge in edges:
        degrees[edge['source']] += edge['count']
        degrees[edge['target']] += edge['count']
    volumes = degrees.copy()
    adjacency = [[] for _ in range(n)]
    for edge in edges:
        a, b, w = edge['source'], edge['target'], edge['count']
        if a != b:
            adjacency[a].append((b, w))
            adjacency[b].append((a, w))
    passes = 0
    moves = 0
    converged = m == 0
    while m and passes < max_passes:
        moved = False
        for node in range(n):
            source = labels[node]
            weights = {}
            for neighbor, weight in adjacency[node]:
                target = labels[neighbor]
                weights[target] = weights.get(target, 0) + weight
            own_weight = weights.get(source, 0)
            best, best_gain = source, 0
            for target in sorted(weights):
                if target == source:
                    continue
                gain = 2 * m * (weights[target] - own_weight) - degrees[node] * (
                    volumes[target] - volumes[source] + degrees[node]
                )
                if gain > best_gain:
                    best, best_gain = target, gain
            if best != source:
                if moves == 9007199254740991:
                    raise ValueError('Move count exceeds the safe integer limit')
                labels[node] = best
                volumes[source] -= degrees[node]
                volumes[best] += degrees[node]
                moves += 1
                moved = True
        passes += 1
        if not moved:
            converged = True
            break
    return labels, passes, moves, converged


def cooccurrence_local_move(units: list[str], window: int, max_passes: int) -> dict:
    """Deterministic one-level modularity moves; this is not full Louvain.

    Visit nodes by first-appearance ID. Consider neighboring communities in
    ascending ID order; take the greatest strictly positive exact integer gain.
    Ties retain the earliest community ID. Self-loops affect weighted degree,
    but not weights from a node to its own or another community. Aggregation is
    intentionally absent, and a caller-provided pass limit may stop early.
    """
    if type(max_passes) is not int or max_passes <= 0 or max_passes > 9007199254740991:
        raise ValueError('max_passes must be a positive safe integer')
    report = cooccurrence_degrees(units, window)
    graph = report['graph']
    m = graph['totalPairs']
    if m > 33554431:
        raise ValueError('Graph edge weight exceeds the exact-gain limit')
    n = len(graph['nodes'])
    initial_labels = list(range(n))
    initial = cooccurrence_modularity(units, window, initial_labels)['value'] if m else None
    labels, passes, moves, converged = _weighted_local_move(n, graph['edges'], m, max_passes)
    final = cooccurrence_modularity(units, window, labels)['value'] if m else None
    return {
        'kind': 'observed' if m else 'unavailable',
        'reason': None if m else 'Graph has no edge weight',
        'graph': graph,
        'partition': labels,
        'passes': passes,
        'moveCount': moves,
        'converged': converged,
        'maxPasses': max_passes,
        'initialModularity': initial,
        'finalModularity': final,
        'maxTotalEdgeWeight': 33554431,
        'phase': 'local move only',
    }


def cooccurrence_aggregate(units: list[str], window: int, labels: list[int]) -> dict:
    """Contract a caller-supplied partition, retaining loops and original mapping."""
    scored = cooccurrence_modularity(units, window, labels)
    graph = scored['graph']
    mapping = {}
    nodes = []
    node_to_aggregate = []
    for original, label in enumerate(labels):
        if label not in mapping:
            mapping[label] = len(nodes)
            nodes.append({'id': len(nodes), 'label': label, 'memberNodeIds': [], 'tokenCount': 0})
        index = mapping[label]
        node_to_aggregate.append(index)
        nodes[index]['memberNodeIds'].append(original)
        nodes[index]['tokenCount'] += graph['nodes'][original]['count']
    edge_ids = {}
    edges = []
    for edge in graph['edges']:
        a, b = node_to_aggregate[edge['source']], node_to_aggregate[edge['target']]
        key = (min(a, b), max(a, b))
        if key not in edge_ids:
            edge_ids[key] = len(edges)
            edges.append({'source': key[0], 'target': key[1], 'count': 0})
        edges[edge_ids[key]]['count'] += edge['count']
    return {
        'kind': 'observed',
        'graph': graph,
        'nodes': nodes,
        'edges': edges,
        'nodeToAggregate': node_to_aggregate,
        'totalPairs': graph['totalPairs'],
        'partitionModularity': scored['value'],
        'directed': False,
    }


def cooccurrence_louvain(units: list[str], window: int, max_passes: int, max_levels: int) -> dict:
    """Run deterministic multilevel modularity optimisation with explicit limits."""
    for name, value in (('max_passes', max_passes), ('max_levels', max_levels)):
        if type(value) is not int or value <= 0 or value > 9007199254740991:
            raise ValueError(f'{name} must be a positive safe integer')
    graph = cooccurrence_graph(units, window)
    m = graph['totalPairs']
    if m > 33554431:
        raise ValueError('Graph edge weight exceeds the exact-gain limit')
    n = len(graph['nodes'])
    partition = list(range(n))
    initial = cooccurrence_modularity(units, window, partition)['value'] if m else None
    edges = graph['edges']
    levels = []
    converged = not m
    for _ in range(max_levels if m else 0):
        labels, passes, moves, done = _weighted_local_move(n, edges, m, max_passes)
        ids = {}
        mapping = []
        for label in labels:
            if label not in ids:
                ids[label] = len(ids)
            mapping.append(ids[label])
        groups = len(ids)
        levels.append(
            {
                'nodeCount': n,
                'edgeCount': len(edges),
                'passes': passes,
                'moveCount': moves,
                'converged': done,
                'communityCount': groups,
                'nodeToCommunity': mapping,
            }
        )
        partition = [mapping[i] for i in partition]
        if not done:
            break
        if groups == n:
            converged = True
            break
        merged = {}
        for edge in edges:
            a, b = mapping[edge['source']], mapping[edge['target']]
            pair = (min(a, b), max(a, b))
            merged[pair] = merged.get(pair, 0) + edge['count']
        edges = [{'source': a, 'target': b, 'count': count} for (a, b), count in merged.items()]
        n = groups
    final = cooccurrence_modularity(units, window, partition)['value'] if m else None
    return {
        'kind': 'observed' if m else 'unavailable',
        'reason': None if m else 'Graph has no edge weight',
        'graph': graph,
        'partition': partition,
        'levels': levels,
        'converged': converged,
        'maxPasses': max_passes,
        'maxLevels': max_levels,
        'initialModularity': initial,
        'finalModularity': final,
        'maxTotalEdgeWeight': 33554431,
        'phase': 'multilevel',
    }
