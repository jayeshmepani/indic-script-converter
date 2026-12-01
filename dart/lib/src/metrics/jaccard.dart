/// Jaccard similarity of supplied units, without implicit normalization.
Map<String, Object?> jaccardSimilarity(List<String> left, List<String> right) {
  final a = left.toSet();
  final b = right.toSet();
  final numerator = a.intersection(b).length;
  final denominator = a.union(b).length;
  return {
    'kind': denominator == 0 ? 'unavailable' : 'observed',
    'value': denominator == 0 ? null : numerator / denominator,
    'reason': denominator == 0 ? 'The union is empty' : null,
    'numerator': numerator,
    'denominator': denominator,
  };
}
