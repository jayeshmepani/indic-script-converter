/// Mean forward/reverse MTLD for supplied tokens at threshold 0.72.
Map<String, Object?> mtld(List<String> tokens) {
  (int, double) factors(Iterable<String> sequence) {
    final types = <String>{};
    var size = 0;
    var complete = 0;
    for (final token in sequence) {
      types.add(token);
      size++;
      if (25 * types.length <= 18 * size) {
        complete++;
        size = 0;
        types.clear();
      }
    }
    final partial = size > 0 ? (1 - types.length / size) / 0.28 : 0.0;
    return (complete, partial);
  }

  final (fc, fp) = factors(tokens);
  final (rc, rp) = factors(tokens.reversed);
  final ff = fc + fp;
  final rf = rc + rp;
  final valid = ff > 0 && rf > 0;
  final fv = valid ? tokens.length / ff : null;
  final rv = valid ? tokens.length / rf : null;
  return {
    'kind': valid ? 'observed' : 'unavailable',
    'value': valid ? (fv! + rv!) / 2 : null,
    'reason': valid ? null : 'No factors observed',
    'tokenCount': tokens.length,
    'threshold': 0.72,
    'forwardCompleteFactors': fc,
    'forwardPartialFactor': fp,
    'reverseCompleteFactors': rc,
    'reversePartialFactor': rp,
    'forwardValue': fv,
    'reverseValue': rv,
    'unit': 'caller-supplied tokens',
  };
}
