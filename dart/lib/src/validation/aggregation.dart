const _kinds = ['observed', 'N/A', 'unavailable', 'uncertain'];

/// Weight caller-supplied [0, 1] utilities at 70% applicable weight coverage.
Map<String, Object?> aggregateFeatureUtilities(
  List<Map<String, Object?>> features, {
  List<String> mandatoryConstraints = const [],
}) {
  final blocked = <int>[];
  for (var i = 0; i < mandatoryConstraints.length; i++) {
    final kind = mandatoryConstraints[i];
    if (!_kinds.contains(kind)) {
      throw ArgumentError('Unknown mandatory constraint state');
    }
    if (kind != 'observed') blocked.add(i);
  }
  final applicable = <(double, double?)>[];
  var total = 0.0;
  var largest = 0.0;
  for (final feature in features) {
    if (!['kind', 'weight', 'value'].every(feature.containsKey)) {
      throw ArgumentError('Features require kind, weight and value');
    }
    final kind = feature['kind'];
    final weight = feature['weight'];
    final value = feature['value'];
    if (!_kinds.contains(kind)) throw ArgumentError('Unknown feature state');
    if (weight is! num || !weight.isFinite || weight < 0) {
      throw ArgumentError('Weights must be finite nonnegative numbers');
    }
    double? utility;
    if (kind == 'observed') {
      if (value is! num || !value.isFinite || value < 0 || value > 1) {
        throw ArgumentError('Observed utilities must be numbers in [0, 1]');
      }
      utility = value.toDouble();
    } else if (value != null) {
      throw ArgumentError('Missing utilities must have a null value');
    }
    if (kind != 'N/A') {
      final w = weight.toDouble();
      applicable.add((w, utility));
      total += w;
      if (w > largest) largest = w;
    }
  }
  const minNormal = 2.2250738585072014e-308;
  final scale =
      largest > 0 && (!total.isFinite || largest < minNormal) ? largest : 1.0;
  var applicableWeight = 0.0;
  var observedWeight = 0.0;
  var numerator = 0.0;
  for (final (weight, value) in applicable) {
    final scaledWeight = weight / scale;
    applicableWeight += scaledWeight;
    if (value != null) {
      observedWeight += scaledWeight;
      numerator += scaledWeight * value;
    }
  }
  final coverage =
      applicableWeight > 0 ? observedWeight / applicableWeight : null;
  String? reason;
  if (blocked.isNotEmpty) {
    reason = 'Mandatory constraints could not be evaluated';
  } else if (coverage == null) {
    reason = 'No positive applicable weight';
  } else if (coverage < 0.7) {
    reason = 'Observed weight coverage is below 70%';
  }
  return {
    'kind': reason == null ? 'observed' : 'unavailable',
    'value': reason == null ? numerator / observedWeight : null,
    'reason': reason,
    'coverage': coverage,
    'numerator': numerator,
    'observedWeight': observedWeight,
    'applicableWeight': applicableWeight,
    'weightScale': scale,
    'unevaluatedMandatoryIndices': blocked,
  };
}
