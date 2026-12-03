import '../validation/decision.dart';

import 'dart:math';

/// Weighted phone edit cost and deterministic traceback. Missing substitutions
/// are forbidden; zero cost alone does not certify a linguistic license.
Map<String, Object?> weightedPhoneEditDistance(
  List<String> source,
  List<String> target,
  num insertionCost,
  num deletionCost,
  List<List<Object?>> substitutions,
  num threshold,
) {
  if ([...source, ...target].any((v) => v.isEmpty)) {
    throw ArgumentError('Phones must be nonempty strings');
  }
  bool validCost(Object? v) => v is num && v.isFinite && v >= 0;
  if (![insertionCost, deletionCost, threshold].every(validCost)) {
    throw ArgumentError('Costs and threshold must be finite and nonnegative');
  }
  final weights = <(String, String), double>{};
  for (final row in substitutions) {
    if (row.length != 3) {
      throw ArgumentError('Invalid substitution triple');
    }
    final a = row[0];
    final b = row[1];
    final cost = row[2];
    if (a is! String ||
        a.isEmpty ||
        b is! String ||
        b.isEmpty ||
        cost is! num ||
        !validCost(cost)) {
      throw ArgumentError('Invalid substitution triple');
    }
    if (a == b || weights.containsKey((a, b))) {
      throw ArgumentError('Duplicate or identical substitution pair');
    }
    weights[(a, b)] = cost.toDouble();
  }
  final n = source.length;
  final m = target.length;
  final dp = List.generate(
    n + 1,
    (_) => List<double>.filled(m + 1, double.infinity),
  );
  final back = List.generate(
    n + 1,
    (_) => List<(String, int, int, double)?>.filled(m + 1, null),
  );
  dp[0][0] = 0;
  for (var i = 0; i <= n; i++) {
    for (var j = 0; j <= m; j++) {
      if (i == 0 && j == 0) continue;
      final choices = <(double, String, int, int, double)>[];
      if (i > 0 && j > 0) {
        final a = source[i - 1];
        final b = target[j - 1];
        final cost = a == b ? 0.0 : weights[(a, b)];
        if (cost != null) {
          choices.add((
            dp[i - 1][j - 1] + cost,
            a == b ? 'match' : 'substitute',
            i - 1,
            j - 1,
            cost,
          ));
        }
      }
      if (i > 0) {
        choices.add((
          dp[i - 1][j] + deletionCost,
          'delete',
          i - 1,
          j,
          deletionCost.toDouble(),
        ));
      }
      if (j > 0) {
        choices.add((
          dp[i][j - 1] + insertionCost,
          'insert',
          i,
          j - 1,
          insertionCost.toDouble(),
        ));
      }
      var selected = choices.first;
      for (final choice in choices.skip(1)) {
        if (choice.$1 < selected.$1) selected = choice;
      }
      dp[i][j] = selected.$1;
      back[i][j] = (selected.$2, selected.$3, selected.$4, selected.$5);
    }
  }
  final total = dp[n][m];
  final result = <String, Object?>{
    'kind': total.isFinite ? 'observed' : 'unavailable',
    'cost': null,
    'normalizedCost': null,
    'threshold': threshold.toDouble(),
    'withinThreshold': null,
    'zeroCost': null,
    'trace': null,
    'normalizationLength': max(n, m),
    'reason': null,
  };
  if (!total.isFinite) {
    result['reason'] = 'Edit cost exceeds the finite numeric range';
    return result;
  }
  final trace = <Map<String, Object?>>[];
  var i = n;
  var j = m;
  while (i > 0 || j > 0) {
    final (operation, pi, pj, cost) = back[i][j]!;
    trace.add({
      'operation': operation,
      'sourceIndex': operation == 'insert' ? null : pi,
      'targetIndex': operation == 'delete' ? null : pj,
      'cost': cost,
    });
    i = pi;
    j = pj;
  }
  result.addAll({
    'cost': total,
    'normalizedCost': n > 0 || m > 0 ? total / max(n, m) : null,
    'withinThreshold': total <= threshold,
    'zeroCost': total == 0,
    'trace': trace.reversed.toList(),
  });
  return result;
}

/// Templates and costs are caller-licensed; candidate completeness is asserted.
Map<String, Object?> comparePhoneCandidates(
  List<List<String>> candidates,
  List<List<String>> templates,
  num insertionCost,
  num deletionCost,
  List<List<Object?>> substitutions,
  num threshold,
) {
  weightedPhoneEditDistance(
    [],
    [],
    insertionCost,
    deletionCost,
    substitutions,
    threshold,
  );
  for (final seq in [...candidates, ...templates]) {
    if (seq.any((p) => p.isEmpty)) {
      throw ArgumentError('Phones must be nonempty strings');
    }
  }
  if (candidates.isEmpty || templates.isEmpty) {
    return {
      'kind': 'unavailable',
      'reason': 'Candidates and licensed templates are required',
      'candidates': [],
      'decision': null,
    };
  }
  final results = <Map<String, Object?>>[];
  for (final candidate in candidates) {
    Map<String, Object?>? best;
    for (var index = 0; index < templates.length; index++) {
      final result = weightedPhoneEditDistance(
        candidate,
        templates[index],
        insertionCost,
        deletionCost,
        substitutions,
        threshold,
      );
      if (result['kind'] == 'observed' &&
          (best == null ||
              (result['cost']! as num) <
                  ((best['result']! as Map<String, Object?>)['cost']!
                      as num))) {
        best = {'templateIndex': index, 'result': result};
      }
    }
    if (best == null) {
      return {
        'kind': 'unavailable',
        'reason': 'No finite edit cost for a candidate',
        'candidates': results,
        'decision': null,
      };
    }
    results.add(best);
  }
  return {
    'kind': 'observed',
    'reason': null,
    'candidates': results,
    'decision': candidateDecision(
      results
          .map((r) => (r['result']! as Map<String, Object?>)['cost']! as num)
          .toList(),
    ),
  };
}
