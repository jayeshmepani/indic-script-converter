# lipimala

[![pub version](https://img.shields.io/pub/v/lipimala.svg?style=flat-square)](https://pub.dev/packages/lipimala/)
[![PyPI version](https://img.shields.io/pypi/v/lipimala.svg?style=flat-square)](https://pypi.org/project/lipimala/)
[![npm version](https://img.shields.io/npm/v/lipimala.svg?style=flat-square)](https://www.npmjs.com/package/lipimala)
[![Packagist version](https://img.shields.io/packagist/v/jayeshmepani/lipimala.svg?style=flat-square)](https://packagist.org/packages/jayeshmepani/lipimala)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)

Transliterate between IAST-style Latin, Devanagari, and Gujarati in Dart, JavaScript, Python, and PHP. The library also provides canonical IAST conversion, direct Devanagari–Gujarati conversion, and readable Plain-English or Hunterian output.

## Install

| Language | Install | Runtime |
| --- | --- | --- |
| Dart | `dart pub add lipimala` | Dart 3.0+ |
| JavaScript | `npm install lipimala` | Node.js 20+; ES modules |
| Python | `pip install lipimala` | Python 3.12+ |
| PHP | `composer require jayeshmepani/lipimala` | PHP 8.3+ |

## Quick start

### Dart

```dart
import 'package:lipimala/lipimala.dart';

void main() {
  print('Kṛṣṇa'.toDevanagariFromIast()); // कृष्ण
  print('કૃષ્ણ'.toCanonicalIastFromGujarati()); // kṛṣṇa
  print('कानपुर'.toPlainEnglishFromDevanagari()); // kaanpur
}
```

### JavaScript

```js
import {
  toDevanagariFromIast,
  toCanonicalIastFromGujarati,
  toPlainEnglishFromDevanagari,
} from 'lipimala';

console.log(toDevanagariFromIast('Kṛṣṇa')); // कृष्ण
console.log(toCanonicalIastFromGujarati('કૃષ્ણ')); // kṛṣṇa
console.log(toPlainEnglishFromDevanagari('कानपुर')); // kaanpur
```

### Python

```python
from lipimala import (
    to_devanagari_from_iast,
    to_canonical_iast_from_gujarati,
    to_plain_english_from_devanagari,
)

print(to_devanagari_from_iast('Kṛṣṇa'))  # कृष्ण
print(to_canonical_iast_from_gujarati('કૃષ્ણ'))  # kṛṣṇa
print(to_plain_english_from_devanagari('कानपुर'))  # kaanpur
```

### PHP

```php
<?php

use function Lipimala\toDevanagariFromIast;
use function Lipimala\toCanonicalIastFromGujarati;
use function Lipimala\toPlainEnglishFromDevanagari;

echo toDevanagariFromIast('Kṛṣṇa'); // कृष्ण
echo toCanonicalIastFromGujarati('કૃષ્ણ'); // kṛṣṇa
echo toPlainEnglishFromDevanagari('कानपुर'); // kaanpur
```

## Supported conversions

| Input | Output |
| --- | --- |
| IAST-style and extended Latin | Devanagari or Gujarati |
| Devanagari or Gujarati | Canonical IAST |
| Devanagari or Gujarati | Plain English or Hunterian |
| Devanagari | Gujarati |
| Gujarati | Devanagari |

Forward Latin conversion supports the `strictIast`, `iso15919Core`, and `extendedIndic` profiles. The default is `extendedIndic`. Canonical reverse conversion represents the visible script text. Plain English and Hunterian are pronunciation-oriented renderings.

Hunterian here is the simplified ASCII form used on maps and signs. A long vowel is one letter (`जान` → `jan`), and consonant dots are removed (`ट` and `त` are both `t`). It does not write 1954 macrons (`jān`) or the 19th-century acute accent (`ján`). Canonical IAST keeps that precise spelling. The rules are in the [API reference](https://jayeshmepani.github.io/indic-script-converter/#hunterian-form).

## Natural readable Latin

`1.2.0` added an opt-in Devanagari and Gujarati reading (hardened in `1.2.1` for Unicode 18, ISO 15919, Gujarati Khoja, and cross-runtime round-trip parity). The default stays the 1.1 output. For historical or metrical Indo-Aryan verse (such as Awadhi, Braj Bhasha, or Prakrit, which preserve short medial/final vowels), pass `BrahmicLanguage.sanskrit` or `BrahmicSchwaDeletionPolicy.none`. Examples for Dart, JavaScript, Python, and PHP are in the [API reference](https://jayeshmepani.github.io/indic-script-converter/#plain-examples).

## Script coverage

The Brahmic converters support Devanagari and Gujarati, including their assigned characters and relevant auxiliary signs in these ranges:

- Devanagari: `U+0900–U+097F`
- Gujarati: `U+0A80–U+0AFF`
- Common Indic Number Forms: `U+A830–U+A839`
- Devanagari Extended: `U+A8E0–U+A8FF`
- Vedic Extensions: assigned characters in `U+1CD0–U+1CFA`
- Devanagari Extended-A: `U+11B00–U+11B0A`
- Formatting controls: ZWJ, ZWNJ, CGJ, variation selectors (`U+FE00–U+FE0F`, `U+E0100–U+E01EF`), and dotted circle

Vowels, consonants, nasal and visarga signs, Gujarati Arabic-transliteration marks, editorial signs, and numeric symbols are handled according to their role. Unknown or unassigned characters follow the selected unknown-character policy.

## Unicode scalar inspection

`inspectUnicodeScalars` (Python: `inspect_unicode_scalars`) returns the original
text, its Unicode scalar count, and the scalar values in logical order. For
`कि𑬀`, the count is 3 and the values are `[0x0915, 0x093F, 0x11B00]`.
The input is inspected as supplied, including combining marks and invisible
metadata. If the input contains an unpaired surrogate, the original input is
retained and the scalar status is `unavailable`, with a null count and values.
Scalar counts differ from grapheme, akṣara, and spoken syllable counts.

`inspectGraphemes` (Python: `inspect_graphemes`) returns Unicode 18.0
extended grapheme clusters and their boundaries in Unicode scalar offsets. It
inspects the original text without normalization, and its clusters join back to
the original input. Malformed input is retained with an unavailable status.

`inspectTokenStatistics` (Python: `inspect_token_statistics`) computes the
type-token ratio, unigram Shannon entropy in bits, hapax and dislegomena counts
and ratios, Yule's K, and Simpson concentration and diversity from a
caller-supplied list of tokens. Tokens are compared exactly as supplied. For
an empty list, ratios and measures are unavailable while counts are zero.
Simpson measures are unavailable when fewer than two tokens are supplied.
Entropy uses a fixed-order binary64 approximation of the base-2 logarithm,
with matching arithmetic across the four runtimes.
`inspectMovingAverageTtr` (Python: `inspect_moving_average_ttr`) computes
moving-average TTR for a caller-selected token window. If the text has fewer
tokens than the window size, the measure is unavailable.

## Analysis result states

The result constructors `observed`, `notApplicable`, `unavailable`, and
`uncertain` produce records with `kind`, `value`, and `reason` fields. Python
uses `not_applicable`; PHP exposes these functions in the `Lipimala\Validation`
namespace. An observed value must be non-null, but may be zero, false, or an
empty string. The other states have a null value and an optional textual reason:
`N/A` means a measure does not apply, `unavailable` means required evidence is
missing, and `uncertain` means the evidence does not determine an answer.
Existing inspection functions retain their documented result formats.

## Exact source recovery

Visible transliteration may not retain distinctions such as capitalization, input aliases, or Unicode normalization. Use a `TransliterationResult` envelope when source and rendered text should travel together:

```js
import { toDevanagari } from 'lipimala';

const result = toDevanagari('Kṛṣṇa');
console.log(result.rendered);          // कृष्ण
console.log(result.restoreOriginal()); // Kṛṣṇa
```

For a standalone rendered string, enable `embedExactSourceMetadata` and use the corresponding exact reverse function. The invisible Unicode-tag metadata may be removed by systems that sanitize default-ignorable characters; use the envelope when that is a concern.

Canonical reverse functions always derive IAST from visible Brahmic text. Smart reverse functions use valid embedded metadata when present and otherwise return canonical IAST. Exact reverse functions require valid metadata.

## Development plan

For the post-1.2.1 scope, current implementation status, remaining work, and
contribution constraints, see [the implementation plan](docs/implementation-plan.md)
and [the scientific roadmap](docs/future-roadmap.md).

## Package documentation

- [API reference](https://jayeshmepani.github.io/indic-script-converter/)
- [Dart](./dart/README.md)
- [JavaScript](./javascript/README.md)
- [Python](./python/README.md)
- [PHP implementation and usage](https://github.com/jayeshmepani/indic-script-converter-php#readme) — maintained as the `php/` Git submodule.

## License

MIT. See [LICENSE](./LICENSE).

Jaccard similarity compares sets of caller-supplied string units without implicit
normalization. It reports intersection and union counts and marks an empty union
as unavailable. Use `jaccardSimilarity` (Python: `jaccard_similarity`; PHP:
`Lipimala\Metrics\jaccardSimilarity`).

`ngramStatistics` (Python: `ngram_statistics`; PHP: `Lipimala\Metrics\ngramStatistics`)
calculates distinct-n and repeat rate over overlapping n-grams of caller-supplied
string units. It reports total and unique counts, compares units exactly without
normalization, and marks both rates unavailable when no n-gram can be formed.

`ngramNovelty` (Python: `ngram_novelty`; PHP: `Lipimala\Metrics\ngramNovelty`)
compares each overlapping generated n-gram with an explicit reference. It reports
novel and total generated counts, and returns unavailable if either side has no
n-grams. Units are compared as supplied, with no automatic normalization.

`constraintSatisfaction` (Python: `constraint_satisfaction`; PHP:
`Lipimala\Metrics\constraintSatisfaction`) reports the fraction of supplied
tested constraints that passed, together with counts and violations. It reports
unavailable if no constraints were tested and does not evaluate the rules itself.

`precisionAtK` (Python: `precision_at_k`; PHP: `Lipimala\Metrics\precisionAtK`)
computes precision over binary relevance judgments for the first k ranked items.
It reports unavailable if fewer than k items or any unjudged item appears in the
top k, and includes the relevant, retrieved and judged counts.

`binaryClassificationMetrics` (Python: `binary_classification_metrics`; PHP:
`Lipimala\Validation\binaryClassificationMetrics`) computes item-level binary
accuracy and positive-class precision, recall and F1 from supplied labels. Pairs
containing null are excluded and counted; undefined measures are unavailable.
F1 is unavailable when precision or recall is undefined.

`boundaryMetrics` (Python: `boundary_metrics`; PHP: `Lipimala\Validation\boundaryMetrics`)
compares unique caller-supplied Unicode scalar boundary offsets and returns
precision, recall, F1 and match counts. The caller must choose endpoint policy
and verify offsets against the same text. An empty side makes its corresponding
ratio and F1 unavailable; no text or segmentation is inferred.

`brierScore` (Python: `brier_score`; PHP: `Lipimala\Validation\brierScore`)
returns the mean squared probability error for supplied binary outcomes and
probabilities. Null pairs are excluded and counted; no evaluable pairs produces
an unavailable score. Brier score alone does not establish calibration.

`exactPatternMatch` (Python: `exact_pattern_match`; PHP:
`Lipimala\Validation\exactPatternMatch`) compares paired pattern strings exactly,
without normalization. It reports matches, evaluable and excluded counts; null
pairs are excluded, while empty strings are valid patterns. No evaluable pairs
produce an unavailable score. Callers choose their comparison and input policy.

`adjustPValues` (Python: `adjust_p_values`; PHP:
`Lipimala\Validation\adjustPValues`) computes Bonferroni or
Benjamini-Hochberg adjusted p-values for a declared family, retaining input
order. Supply every p-value in the family: null and nonfinite values are
rejected, and an empty family is unavailable. Statistical error control
depends on valid p-values, the chosen family and method assumptions.

`candidateDecision` (Python: `candidate_decision`; PHP:
`Lipimala\Validation\candidateDecision`) applies the roadmap's three-valued
rule to caller-supplied minimum costs for candidate readings. All zero costs
pass, all positive costs fail, and a mixture is uncertain; no candidates is
unavailable. Callers are responsible for supplying complete plausible readings
and their minimum costs against licensed templates. This function does not
generate pronunciations, templates or edit distances.

`lengthDispersion` (Python: `length_dispersion`; PHP:
`Lipimala\Metrics\lengthDispersion`) computes mean, median, population variance,
standard deviation, coefficient of variation, and length-histogram entropy for
caller-supplied nonnegative safe integer lengths. The caller defines the unit;
no tokenization is performed. Empty input is unavailable and CV is unavailable
when the mean is zero. Entropy uses the existing binary64 approximation.

`rougeN` (Python: `rouge_n`; PHP: `Lipimala\Metrics\rougeN`)
computes single-reference clipped n-gram recall over caller-supplied string units.
It returns overlap, reference and candidate n-gram counts; no reference n-grams
means unavailable. A candidate without n-grams has zero recall when reference
n-grams exist. The caller supplies tokenization and normalization. This does not
implement multi-reference aggregation or other ROUGE variants.

`rougeNScores` (Python: `rouge_n_scores`; PHP: `Lipimala\Metrics\rougeNScores`)
reports single-reference clipped n-gram precision, recall, and F1 with counts.
Precision or recall is unavailable when its denominator is zero; F1 is
unavailable when either is unavailable. The existing `rougeN` recall API is
unchanged. Multi-reference aggregation and other ROUGE variants remain separate.

`rougeNBestReference` (Python: `rouge_n_best_reference`; PHP:
`Lipimala\Metrics\rougeNBestReference`) takes the maximum single-reference
ROUGE-N recall, reporting each score and all tied best-reference indices.
No references, or any reference without n-grams, makes the aggregate
unavailable; the pairwise results remain visible. This policy does not perform
jackknife aggregation or pooled-reference scoring.

`rougeNPooledRecall` (Python: `rouge_n_pooled_recall`; PHP:
`Lipimala\Metrics\rougeNPooledRecall`) sums clipped n-gram overlap and
reference n-gram counts across references. It reports pairwise evidence, counts
and a declared pooled-reference policy. All references must be evaluable; no
references or a reference without n-grams makes the aggregate unavailable.
Tokenization and normalization are caller-supplied. This differs from maximum
pairwise recall and does not implement jackknifing.

`rougeNJackknifeRecall` (Python: `rouge_n_jackknife_recall`; PHP:
`Lipimala\Metrics\rougeNJackknifeRecall`) reports the mean of the best
pairwise ROUGE-N recalls for each leave-one-reference-out set, together with
each individual omitted-reference score and the pairwise evidence. At least two
evaluable references are required. Tokenization and normalization are supplied
by the caller. This score is distinct from the pooled and best-reference APIs.
