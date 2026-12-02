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
