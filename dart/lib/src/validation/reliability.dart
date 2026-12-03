/// Nominal Cohen's kappa over aligned, complete rating pairs.
Map<String, Object?> cohenKappa(List<String?> raterA, List<String?> raterB) {
  if (raterA.length != raterB.length) {
    throw ArgumentError('Rating lists must have equal length');
  }
  final indices = <String, int>{};
  final countsA = <int>[];
  final countsB = <int>[];
  final cells = <(int, int), int>{};
  var evaluated = 0;
  var agreements = 0;
  for (var i = 0; i < raterA.length; i++) {
    final a = raterA[i];
    final b = raterB[i];
    if (a == null || b == null) continue;
    for (final label in [a, b]) {
      if (!indices.containsKey(label)) {
        indices[label] = indices.length;
        countsA.add(0);
        countsB.add(0);
      }
    }
    final row = indices[a]!;
    final col = indices[b]!;
    countsA[row]++;
    countsB[col]++;
    final key = (row, col);
    cells[key] = (cells[key] ?? 0) + 1;
    if (a == b) agreements++;
    evaluated++;
  }
  double? observedAgreement;
  double? expectedAgreement;
  double? numerator;
  double? denominator;
  double? value;
  if (evaluated > 0) {
    observedAgreement = agreements / evaluated;
    var chance = 0.0;
    for (var i = 0; i < indices.length; i++) {
      chance += (countsA[i] / evaluated) * (countsB[i] / evaluated);
    }
    expectedAgreement = chance;
    numerator = observedAgreement - chance;
    denominator = 1 - chance;
    if (denominator != 0) value = numerator / denominator;
  }
  String? reason;
  if (evaluated == 0) {
    reason = 'No complete rating pairs';
  } else if (value == null) {
    reason = 'Expected agreement is one';
  }
  return {
    'kind': value == null ? 'unavailable' : 'observed',
    'value': value,
    'reason': reason,
    'unit': 'item',
    'totalItems': raterA.length,
    'evaluatedItems': evaluated,
    'excludedItems': raterA.length - evaluated,
    'coverage': raterA.isEmpty ? null : evaluated / raterA.length,
    'agreementCount': agreements,
    'observedAgreement': observedAgreement,
    'expectedAgreement': expectedAgreement,
    'numerator': numerator,
    'denominator': denominator,
    'labels': indices.keys.toList(),
    'raterACounts': countsA,
    'raterBCounts': countsB,
    'confusion': [
      for (final entry in cells.entries)
        {'row': entry.key.$1, 'column': entry.key.$2, 'count': entry.value},
    ],
  };
}
