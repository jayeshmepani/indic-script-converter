/// Returns the original text and its Unicode scalar values in logical order.
Map<String, Object?> inspectUnicodeScalars(String text) {
  final units = text.codeUnits;
  for (var i = 0; i < units.length; i++) {
    final unit = units[i];
    if (unit >= 0xD800 && unit <= 0xDBFF) {
      if (i + 1 >= units.length ||
          units[i + 1] < 0xDC00 ||
          units[i + 1] > 0xDFFF) {
        return <String, Object?>{
          'original': text,
          'scalarStatus': 'unavailable',
          'scalarCount': null,
          'scalars': null,
        };
      }
      i++;
    } else if (unit >= 0xDC00 && unit <= 0xDFFF) {
      return <String, Object?>{
        'original': text,
        'scalarStatus': 'unavailable',
        'scalarCount': null,
        'scalars': null,
      };
    }
  }
  final scalars = text.runes.toList(growable: false);
  return <String, Object>{
    'original': text,
    'scalarStatus': 'observed',
    'scalarCount': scalars.length,
    'scalars': scalars,
  };
}
