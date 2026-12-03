import { pointwiseMutualInformation } from './pmi.js';
import { inspectUnicodeScalars } from '../text-inspection.js';

/** Count unordered position pairs with 0 < j-i <= window. */
export function cooccurrenceGraph(units, window) {
    if (!Array.isArray(units) || Array.from(units).some((u) => typeof u !== 'string')) {
        throw new TypeError('Expected an array of strings');
    }
    if (units.some((u) => inspectUnicodeScalars(u).scalarStatus !== 'observed')) {
        throw new RangeError('Tokens must contain valid Unicode scalars');
    }
    if (!Number.isSafeInteger(window) || window <= 0) {
        throw new RangeError('Window must be a positive safe integer');
    }
    const nodeIds = new Map(),
        nodes = [],
        ids = [];
    for (const token of units) {
        if (!nodeIds.has(token)) {
            nodeIds.set(token, nodes.length);
            nodes.push({ id: nodes.length, unit: token, count: 0 });
        }
        const index = nodeIds.get(token);
        nodes[index].count++;
        ids.push(index);
    }
    const edgeIds = new Map(),
        edges = [];
    let total = 0;
    for (let i = 0; i < ids.length; i++) {
        for (let j = i + 1; j < Math.min(ids.length, i + window + 1); j++) {
            const low = Math.min(ids[i], ids[j]),
                high = Math.max(ids[i], ids[j]),
                key = JSON.stringify([low, high]);
            if (total === Number.MAX_SAFE_INTEGER) {
                throw new RangeError('Pair count exceeds the safe integer limit');
            }
            if (!edgeIds.has(key)) {
                edgeIds.set(key, edges.length);
                edges.push({ source: low, target: high, count: 0 });
            }
            edges[edgeIds.get(key)].count++;
            total++;
        }
    }
    return {
        kind: 'observed',
        unit: 'caller-supplied string',
        directed: false,
        window,
        tokenCount: units.length,
        totalPairs: total,
        nodes,
        edges,
    };
}
export const cooccurrence_graph = cooccurrenceGraph;

/** Undirected degree and count-weighted degree; a self-loop contributes twice. */
export function cooccurrenceDegrees(units, window) {
    const graph = cooccurrenceGraph(units, window);
    const nodes = graph.nodes.map((node) => ({ id: node.id, degree: 0, weightedDegree: 0 }));
    for (const edge of graph.edges) {
        for (const index of [edge.source, edge.target]) {
            const stat = nodes[index];
            if (
                stat.degree === Number.MAX_SAFE_INTEGER ||
                stat.weightedDegree > Number.MAX_SAFE_INTEGER - edge.count
            ) {
                throw new RangeError('Degree exceeds the safe integer limit');
            }
            stat.degree++;
            stat.weightedDegree += edge.count;
        }
    }
    return { kind: 'observed', graph, nodes, selfLoopContribution: 2 };
}
export const cooccurrence_degrees = cooccurrenceDegrees;

/** Unweighted local clustering over distinct neighbors, excluding self-loops. */
export function cooccurrenceClustering(units, window) {
    const graph = cooccurrenceGraph(units, window);
    const neighbors = graph.nodes.map(() => new Set());
    for (const edge of graph.edges) {
        const a = edge.source,
            b = edge.target;
        if (a !== b) {
            neighbors[a].add(b);
            neighbors[b].add(a);
        }
    }
    const nodes = neighbors.map((ns, id) => {
        const list = [...ns],
            degree = list.length;
        const left = degree % 2 === 0 ? degree / 2 : degree;
        const right = degree % 2 === 0 ? degree - 1 : (degree - 1) / 2;
        if (degree >= 2 && left > Math.floor(Number.MAX_SAFE_INTEGER / right)) {
            throw new RangeError('Neighbor-pair count exceeds the safe integer limit');
        }
        const possible = degree >= 2 ? left * right : 0;
        let closed = 0;
        for (let i = 0; i < degree; i++) {
            for (let j = i + 1; j < degree; j++) if (neighbors[list[i]].has(list[j])) closed++;
        }
        return {
            id,
            kind: possible ? 'observed' : 'unavailable',
            value: possible ? closed / possible : null,
            reason: possible ? null : 'Fewer than two distinct neighbors',
            neighborCount: degree,
            closedPairs: closed,
            possiblePairs: possible,
        };
    });
    return { kind: 'observed', graph, nodes, weighting: 'unweighted', selfLoops: 'excluded' };
}
export const cooccurrence_clustering = cooccurrenceClustering;

/** PMI on both orientations of each position pair, including doubled self-loops. */
export function cooccurrencePmi(units, window) {
    const report = cooccurrenceDegrees(units, window),
        graph = report.graph,
        pairs = graph.totalPairs;
    if (pairs > Math.floor(Number.MAX_SAFE_INTEGER / 2)) {
        throw new RangeError('Oriented pair count exceeds the safe integer limit');
    }
    const total = 2 * pairs;
    const edges = graph.edges.map((edge) => {
        const joint = edge.count * (edge.source === edge.target ? 2 : 1);
        const pmi = pointwiseMutualInformation(
            joint,
            report.nodes[edge.source].weightedDegree,
            report.nodes[edge.target].weightedDegree,
            total,
        );
        return { source: edge.source, target: edge.target, pairCount: edge.count, pmi };
    });
    return {
        kind: total ? 'observed' : 'unavailable',
        reason: total ? null : 'No co-occurrence pairs',
        graph,
        sampleCount: total,
        orientation: 'both directions',
        edges,
    };
}
export const cooccurrence_pmi = cooccurrencePmi;

/** Count-weighted undirected modularity for an explicit node partition. */
export function cooccurrenceModularity(units, window, labels) {
    const report = cooccurrenceDegrees(units, window),
        graph = report.graph;
    if (!Array.isArray(labels) || labels.length !== graph.nodes.length) {
        throw new RangeError('One community label is required for each node');
    }
    if (Array.from(labels).some((x) => !Number.isSafeInteger(x) || x < 0)) {
        throw new RangeError('Community labels must be nonnegative safe integers');
    }
    const m = graph.totalPairs;
    if (m > Math.floor(Number.MAX_SAFE_INTEGER / 2)) {
        throw new RangeError('Twice the graph weight exceeds the safe integer limit');
    }
    const groups = [],
        indices = new Map();
    for (let i = 0; i < labels.length; i++) {
        const label = labels[i];
        if (!indices.has(label)) {
            indices.set(label, groups.length);
            groups.push({
                label,
                nodeCount: 0,
                internalWeight: 0,
                weightedDegree: 0,
                contribution: null,
            });
        }
        const group = groups[indices.get(label)];
        group.nodeCount++;
        group.weightedDegree += report.nodes[i].weightedDegree;
    }
    for (const edge of graph.edges) {
        if (labels[edge.source] === labels[edge.target]) {
            groups[indices.get(labels[edge.source])].internalWeight += edge.count;
        }
    }
    let value = null;
    if (m) {
        value = 0;
        for (const g of groups) {
            g.contribution = g.internalWeight / m - (g.weightedDegree / (2 * m)) ** 2;
            value += g.contribution;
        }
    }
    return {
        kind: m ? 'observed' : 'unavailable',
        value,
        reason: m ? null : 'Graph has no edge weight',
        graph,
        totalEdgeWeight: m,
        communities: groups,
        selfLoopDegreeContribution: 2,
    };
}
export const cooccurrence_modularity = cooccurrenceModularity;

/** Deterministic one-level positive modularity moves; aggregation is not included. */
function weightedLocalMove(n, edges, m, maxPasses) {
    const labels = Array.from({ length: n }, (_, i) => i),
        degrees = Array(n).fill(0);
    for (const edge of edges) {
        degrees[edge.source] += edge.count;
        degrees[edge.target] += edge.count;
    }
    const volumes = [...degrees];
    const adjacency = Array.from({ length: n }, () => []);
    for (const edge of edges) {
        const a = edge.source,
            b = edge.target,
            w = edge.count;
        if (a !== b) {
            adjacency[a].push([b, w]);
            adjacency[b].push([a, w]);
        }
    }
    let passes = 0,
        moves = 0,
        converged = m === 0;
    while (passes < maxPasses) {
        if (!m) break;
        let moved = false;
        for (let node = 0; node < n; node++) {
            const source = labels[node],
                weights = new Map();
            for (const [neighbor, weight] of adjacency[node]) {
                const target = labels[neighbor];
                weights.set(target, (weights.get(target) ?? 0) + weight);
            }
            const own = weights.get(source) ?? 0;
            let best = source,
                bestGain = 0;
            for (const target of [...weights.keys()].sort((a, b) => a - b)) {
                if (target === source) continue;
                const gain =
                    2 * m * (weights.get(target) - own) -
                    degrees[node] * (volumes[target] - volumes[source] + degrees[node]);
                if (gain > bestGain) {
                    best = target;
                    bestGain = gain;
                }
            }
            if (best !== source) {
                if (moves === Number.MAX_SAFE_INTEGER) {
                    throw new RangeError('Move count exceeds the safe integer limit');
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
    return { labels, passes, moves, converged };
}

export function cooccurrenceLocalMove(units, window, maxPasses) {
    if (!Number.isSafeInteger(maxPasses) || maxPasses <= 0) {
        throw new RangeError('max_passes must be a positive safe integer');
    }
    const report = cooccurrenceDegrees(units, window),
        graph = report.graph,
        m = graph.totalPairs;
    if (m > 33554431) throw new RangeError('Graph edge weight exceeds the exact-gain limit');
    const n = graph.nodes.length;
    const initial = m
        ? cooccurrenceModularity(
              units,
              window,
              Array.from({ length: n }, (_, i) => i),
          ).value
        : null;
    const { labels, passes, moves, converged } = weightedLocalMove(n, graph.edges, m, maxPasses);
    const final = m ? cooccurrenceModularity(units, window, labels).value : null;
    return {
        kind: m ? 'observed' : 'unavailable',
        reason: m ? null : 'Graph has no edge weight',
        graph,
        partition: labels,
        passes,
        moveCount: moves,
        converged,
        maxPasses,
        initialModularity: initial,
        finalModularity: final,
        maxTotalEdgeWeight: 33554431,
        phase: 'local move only',
    };
}
export const cooccurrence_local_move = cooccurrenceLocalMove;

/** Contract an explicit partition; edge weights and loops are retained. */
export function cooccurrenceAggregate(units, window, labels) {
    const scored = cooccurrenceModularity(units, window, labels),
        graph = scored.graph;
    const mapping = new Map(),
        nodes = [],
        nodeToAggregate = [];
    for (let original = 0; original < labels.length; original++) {
        const label = labels[original];
        if (!mapping.has(label)) {
            mapping.set(label, nodes.length);
            nodes.push({ id: nodes.length, label, memberNodeIds: [], tokenCount: 0 });
        }
        const index = mapping.get(label);
        nodeToAggregate.push(index);
        nodes[index].memberNodeIds.push(original);
        nodes[index].tokenCount += graph.nodes[original].count;
    }
    const edgeIds = new Map(),
        edges = [];
    for (const edge of graph.edges) {
        const a = nodeToAggregate[edge.source],
            b = nodeToAggregate[edge.target],
            low = Math.min(a, b),
            high = Math.max(a, b),
            key = JSON.stringify([low, high]);
        if (!edgeIds.has(key)) {
            edgeIds.set(key, edges.length);
            edges.push({ source: low, target: high, count: 0 });
        }
        edges[edgeIds.get(key)].count += edge.count;
    }
    return {
        kind: 'observed',
        graph,
        nodes,
        edges,
        nodeToAggregate,
        totalPairs: graph.totalPairs,
        partitionModularity: scored.value,
        directed: false,
    };
}
export const cooccurrence_aggregate = cooccurrenceAggregate;

export function cooccurrenceLouvain(units, window, maxPasses, maxLevels) {
    for (const [name, value] of [
        ['max_passes', maxPasses],
        ['max_levels', maxLevels],
    ]) {
        if (!Number.isSafeInteger(value) || value <= 0) {
            throw new RangeError(`${name} must be a positive safe integer`);
        }
    }
    const graph = cooccurrenceGraph(units, window),
        m = graph.totalPairs;
    if (m > 33554431) throw new RangeError('Graph edge weight exceeds the exact-gain limit');
    let n = graph.nodes.length,
        partition = Array.from({ length: n }, (_, i) => i),
        edges = graph.edges,
        converged = !m;
    const initial = m ? cooccurrenceModularity(units, window, partition).value : null,
        levels = [];
    for (let level = 0; level < maxLevels; level++) {
        if (!m) break;
        const {
            labels,
            passes,
            moves,
            converged: done,
        } = weightedLocalMove(n, edges, m, maxPasses);
        const ids = new Map(),
            mapping = labels.map((label) => {
                if (!ids.has(label)) ids.set(label, ids.size);
                return ids.get(label);
            });
        const groups = ids.size;
        levels.push({
            nodeCount: n,
            edgeCount: edges.length,
            passes,
            moveCount: moves,
            converged: done,
            communityCount: groups,
            nodeToCommunity: mapping,
        });
        partition = partition.map((i) => mapping[i]);
        if (!done) break;
        if (groups === n) {
            converged = true;
            break;
        }
        const merged = new Map();
        for (const edge of edges) {
            const a = Math.min(mapping[edge.source], mapping[edge.target]),
                b = Math.max(mapping[edge.source], mapping[edge.target]),
                key = `${a},${b}`;
            if (!merged.has(key)) merged.set(key, { source: a, target: b, count: 0 });
            merged.get(key).count += edge.count;
        }
        edges = [...merged.values()];
        n = groups;
    }
    const final = m ? cooccurrenceModularity(units, window, partition).value : null;
    return {
        kind: m ? 'observed' : 'unavailable',
        reason: m ? null : 'Graph has no edge weight',
        graph,
        partition,
        levels,
        converged,
        maxPasses,
        maxLevels,
        initialModularity: initial,
        finalModularity: final,
        maxTotalEdgeWeight: 33554431,
        phase: 'multilevel',
    };
}
export const cooccurrence_louvain = cooccurrenceLouvain;
