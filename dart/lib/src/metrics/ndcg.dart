import 'dart:math' as math;

/// NDCG@k on a completely supplied reference pool with exponential gains.
Map<String, Object?> ndcgAtK(List<int?> judgments, int k) {
  if (judgments.any((x) => x != null && (x < 0 || x > 52))) {
    throw ArgumentError('Expected integer grades from 0 to 52 or null');
  }
  if (k <= 0 || k > 9007199254740991) {
    throw RangeError('k must be a positive safe integer');
  }
  String? reason = judgments.length < k
      ? 'Fewer than k ranked items'
      : judgments.contains(null)
          ? 'Missing relevance judgments in reference pool'
          : null;
  double? dcg;
  double? idealDcg;
  if (reason == null) {
    final grades = judgments.cast<int>();
    double score(List<int> values) {
      var sum = 0.0;
      for (var rank = 0; rank < k; rank++) {
        final denominator = math.log(rank + 2) / math.ln2;
        sum += (math.pow(2, values[rank]) - 1) / denominator;
      }
      return sum;
    }

    dcg = score(grades);
    final ideal = [...grades]..sort((a, b) => b.compareTo(a));
    idealDcg = score(ideal);
    if (idealDcg == 0) reason = 'Ideal discounted gain is zero';
  }
  return {
    'kind': reason == null ? 'observed' : 'unavailable',
    'value': reason == null ? dcg! / idealDcg! : null,
    'reason': reason,
    'dcg': dcg,
    'idealDcg': idealDcg,
    'k': k,
    'poolSize': judgments.length,
    'judgedCount': judgments.where((x) => x != null).length,
    'gain': '2^grade-1',
    'discount': 'log2(rank+1)',
    'unit': 'ranked item',
  };
}
