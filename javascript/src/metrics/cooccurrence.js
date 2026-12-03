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
