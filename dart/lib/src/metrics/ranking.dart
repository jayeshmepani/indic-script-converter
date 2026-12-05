/// Precision over the first k ranked, fully judged items.
Map<String, Object?> precisionAtK(List<bool?> judgments, int k) {
  if (k <= 0 || k > 9007199254740991) {
    throw RangeError('k must be a positive safe integer');
  }
  final retrieved = judgments.length < k ? judgments.length : k;
  var judged = 0;
  var relevant = 0;
  for (var i = 0; i < retrieved; i++) {
    if (judgments[i] != null) judged++;
    if (judgments[i] ?? false) relevant++;
  }
  final reason = retrieved < k
      ? 'Fewer than k ranked items'
      : judged < k
          ? 'Missing relevance judgments in top k'
          : null;
  return {
    'kind': reason == null ? 'observed' : 'unavailable',
    'value': reason == null ? relevant / k : null,
    'reason': reason,
    'numerator': reason == null ? relevant : null,
    'denominator': k,
    'retrievedCount': retrieved,
    'judgedCount': judged,
    'unit': 'ranked item'
  };
}
