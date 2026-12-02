import 'dart:convert';

/// Distinct-n and repeat rate over supplied string units.
Map<String, Object?> ngramStatistics(List<String> units, int n) {
  if (n <= 0 || n > 9007199254740991) {
    throw RangeError('n must be a positive safe integer');
  }
  final total = units.length < n ? 0 : units.length - n + 1;
  final seen = <String>{};
  for (var i = 0; i < total; i++) {
    seen.add(jsonEncode(units.sublist(i, i + n)));
  }
  final unique = seen.length;
  return {
    'n': n,
    'unit': 'caller-supplied string',
    'total': total,
    'unique': unique,
    'kind': total == 0 ? 'unavailable' : 'observed',
    'reason': total == 0 ? 'No n-grams available' : null,
    'distinctN': total == 0 ? null : unique / total,
    'repeatRate': total == 0 ? null : 1 - unique / total,
  };
}

/// Novelty of generated n-grams compared with an explicit reference.
Map<String, Object?> ngramNovelty(
    List<String> generated, List<String> reference, int n) {
  if (n <= 0 || n > 9007199254740991) {
    throw RangeError('n must be a positive safe integer');
  }
  final total = generated.length < n ? 0 : generated.length - n + 1;
  final referenceTotal = reference.length < n ? 0 : reference.length - n + 1;
  final reason = total == 0
      ? 'No generated n-grams available'
      : referenceTotal == 0
          ? 'No reference n-grams available'
          : null;
  var novelCount = 0;
  if (reason == null) {
    final seen = <String>{};
    for (var i = 0; i < referenceTotal; i++) {
      seen.add(jsonEncode(reference.sublist(i, i + n)));
    }
    for (var i = 0; i < total; i++) {
      if (!seen.contains(jsonEncode(generated.sublist(i, i + n)))) {
        novelCount++;
      }
    }
  }
  return {
    'n': n,
    'unit': 'caller-supplied string',
    'kind': reason == null ? 'observed' : 'unavailable',
    'reason': reason,
    'numerator': reason == null ? novelCount : null,
    'denominator': total,
    'referenceNgramCount': referenceTotal,
    'value': reason == null ? novelCount / total : null
  };
}
