import 'package:lipimala/lipimala.dart';
import 'package:test/test.dart';

void main() {
  test('four-way result semantics preserves valid falsy observations', () {
    for (final value in <Object>[0, false, '']) {
      expect(observed(value), {
        'kind': 'observed',
        'value': value,
        'reason': null,
      });
    }
    for (final entry in <String, Map<String, Object?> Function([String?])>{
      'N/A': notApplicable,
      'unavailable': unavailable,
      'uncertain': uncertain,
    }.entries) {
      expect(entry.value(), {'kind': entry.key, 'value': null, 'reason': null});
      expect(entry.value('needs evidence'), {
        'kind': entry.key,
        'value': null,
        'reason': 'needs evidence',
      });
    }
  });
}
