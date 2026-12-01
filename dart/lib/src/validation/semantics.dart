/// Four-way result semantics for analysis values.
Map<String, Object?> observed(Object value) => {
  'kind': 'observed',
  'value': value,
  'reason': null,
};

Map<String, Object?> notApplicable([String? reason]) => {
  'kind': 'N/A',
  'value': null,
  'reason': reason,
};

Map<String, Object?> unavailable([String? reason]) => {
  'kind': 'unavailable',
  'value': null,
  'reason': reason,
};

Map<String, Object?> uncertain([String? reason]) => {
  'kind': 'uncertain',
  'value': null,
  'reason': reason,
};
