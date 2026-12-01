import 'dart:convert';

import 'grapheme_data.dart';

final Map<String, dynamic> _properties =
    jsonDecode(graphemeData) as Map<String, dynamic>;

String? _property(int value, List<dynamic> ranges) {
  var low = 0;
  var high = ranges.length;
  while (low < high) {
    final middle = (low + high) ~/ 2;
    if (((ranges[middle] as List<dynamic>)[0] as int) <= value) {
      low = middle + 1;
    } else {
      high = middle;
    }
  }
  if (low > 0 && value <= ((ranges[low - 1] as List<dynamic>)[1] as int)) {
    return (ranges[low - 1] as List<dynamic>)[2] as String;
  }
  return null;
}

List<int> _graphemeBoundaries(List<int> scalars) {
  if (scalars.isEmpty) return [0];
  final props = scalars
      .map((v) => _property(v, _properties['gcb'] as List<dynamic>) ?? 'Other')
      .toList();
  final indic = scalars
      .map((v) => _property(v, _properties['incb'] as List<dynamic>))
      .toList();
  final pict = scalars
      .map((v) => _property(v, _properties['ep'] as List<dynamic>) != null)
      .toList();
  final boundaries = <int>[0];
  for (var i = 1; i < scalars.length; i++) {
    final left = props[i - 1];
    final right = props[i];
    var join = false;
    if (left == 'CR' && right == 'LF') {
      join = true;
    } else if (['Control', 'CR', 'LF'].contains(left) ||
        ['Control', 'CR', 'LF'].contains(right)) {
      join = false;
    } else if (left == 'L' && ['L', 'V', 'LV', 'LVT'].contains(right)) {
      join = true;
    } else if (['LV', 'V'].contains(left) && ['V', 'T'].contains(right)) {
      join = true;
    } else if (['LVT', 'T'].contains(left) && right == 'T') {
      join = true;
    } else if (['Extend', 'ZWJ', 'SpacingMark'].contains(right) ||
        left == 'Prepend') {
      join = true;
    } else if (indic[i] == 'Consonant') {
      var j = i - 1;
      while (j >= 0 && indic[j] == 'Extend') {
        j--;
      }
      join = j >= 0 && indic[j] == 'Linker';
    }
    if (!join && pict[i] && left == 'ZWJ') {
      var j = i - 2;
      while (j >= 0 && props[j] == 'Extend') {
        j--;
      }
      join = j >= 0 && pict[j];
    }
    if (!join &&
        left == 'Regional_Indicator' &&
        right == 'Regional_Indicator') {
      var j = i - 1;
      while (j >= 0 && props[j] == 'Regional_Indicator') {
        j--;
      }
      join = (i - 1 - j).isOdd;
    }
    if (!join) boundaries.add(i);
  }
  boundaries.add(scalars.length);
  return boundaries;
}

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

/// Inspects Unicode 18.0 extended grapheme clusters in the original text.
Map<String, Object?> inspectGraphemes(String text) {
  final scalars = inspectUnicodeScalars(text)['scalars'] as List<int>?;
  if (scalars == null) {
    return {
      'original': text,
      'status': 'unavailable',
      'count': null,
      'boundaries': null,
      'clusters': null,
    };
  }
  final boundaries = _graphemeBoundaries(scalars);
  final clusters = <String>[];
  for (var i = 0; i + 1 < boundaries.length; i++) {
    clusters.add(
      String.fromCharCodes(scalars.sublist(boundaries[i], boundaries[i + 1])),
    );
  }
  return {
    'original': text,
    'status': 'observed',
    'count': clusters.length,
    'boundaries': boundaries,
    'clusters': clusters,
  };
}
