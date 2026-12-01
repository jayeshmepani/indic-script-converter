# Post-1.2.1 implementation plan

**Snapshot:** 1 December 2026. This is a status report for the draft work, not a release announcement. The implementation snapshot is monorepo commit `69bb117f6716cdf594fa5af9c5a983862bba64cf`, whose `php` submodule points to PHP commit `623eeacd6ef883e700e2f92cc272fb90eba8816d`. Later commits can change this status; update this document whenever the implementation changes.

**Work location:** [monorepo PR #5](https://github.com/jayeshmepani/indic-script-converter/pull/5) and [PHP PR #1](https://github.com/jayeshmepani/indic-script-converter-php/pull/1), both on `feature/unicode-scalar-inspection`. Continue this work in these existing branches and PRs. The monorepo's `php` directory is a submodule: update and publish the PHP branch first, then update the monorepo gitlink to that PHP commit. Do not create a branch or PR per feature.

**Read next:** [future-roadmap.md](future-roadmap.md) contains the scientific, mathematical, linguistic, and architectural context, definitions, constraints, and formulas. This plan is a status and execution guide; it is not a replacement or a literal copy. The narrowed scope and exclusions in this document govern which parts of that broader roadmap to implement. See also [the root README](../README.md), [transliteration standards](../shared/specification/transliteration_standards.md), and [Unicode handling](../shared/specification/unicode_handling.md).

## How to read the percentages

A percentage is an **exact count of the explicitly named checklist items in that row**, not an estimate of lines of code, linguistic accuracy, effort, test coverage, or overall project completion. For example, 2/5 means that two of five listed components have the narrowly described implementation. A 100% row means its stated implementation checklist exists in the four ports and has tests; it is not proof of correctness on every input, full parity for all possible values, or completion of a wider roadmap section. Some entries are partial despite working code because metadata, source evidence, integration, or empirical validation is missing.

`0%` means no dedicated post-1.2.1 implementation for the specifically named deliverable was identified in this snapshot. Existing conversion routines may contain related behavior and must not be mistaken for a complete new analysis subsystem. `N/A` means excluded, not incomplete. Do not add these fractions together to produce an overall roadmap percentage: their units overlap and linguistic curation and validation are not equal-sized tasks.

## Scope and constraints

### In scope

- Latin representations already targeted by the project, including IAST, ISO 15919 profiles, Extended Indic/Ext-3, Hunterian, and plain/readable output; Devanagari including Extended, Extended-A and Vedic marks; Gujarati including Khoja signs.
- Analysis for those scripts: scalar, grapheme, akṣara, syllable and mātrā units; IPA and profile-dependent phonology; non-neural G2P, sonority, script-trap analysis, morphological context, historical and regional profiles; diplomatic/normalized layers, span alignment and mixed-script analysis; accessibility metadata.
- The applicable quantitative, information-theoretic, readability, corpus, reliability, inference and diagnostic features in roadmap Parts IV–V, plus non-neural prosody and structure analysis requested as supplementary work. Acoustic analysis is in scope when suitable aligned audio and calibration are available.
- Source-backed linguistic property tables, formal catalogs, frequency counts, evaluation data, and tests. Cite the source and license for each data asset and identify uncertainty and convention-specific interpretations.
- Preserve and improve the existing intentional pragmatic fallback policy across **all** conversions. Where an exact technical counterpart is absent, use the closest practical available representation under the applicable convention, while recording that an approximation is not an identity. Exact recovery may require a source envelope or metadata.

### Out of scope for this extension

- Adding pan-Indic scripts such as Bengali, Assamese, Odia, Gurmukhi, Tamil, Telugu, Kannada, or Malayalam; a full Perso-Arabic companion; and non-Indic script profiles. Existing Unicode grapheme support for other scripts is not a new transliteration profile.
- Bangla readability formulas RB1/RB2; UAX #9 bidi reordering for this version; neural G2P, neural language identification, embeddings, learned evaluation metrics, OCR/HTR, forced alignment, neural pitch, parsers, and other neural models. Existing handling of unrelated text must still be preserved; do not assert all input is LTR.
- Full dependency parsing. Dependency distance, clause density, or subordination measures may only be labeled as limited heuristics when actually implemented and supported; otherwise report unavailable/uncertain.
- Gujarati readability calibration is outside this version. Do not apply Hindi coefficients to Gujarati or assert a calibrated result without appropriate evidence.
- Subjective poetry quality and unverified semantic judgments. Never invent a score or confidence to fill a missing feature.

The user also requested count-based corpus statistics and n-gram methods; document their data, assumptions, and limitations. Their inclusion does not authorize neural or opaque learned models. Do not replace the requested compression ratio with an entropy measure under the same name or silently omit a port: the two are different measures. Resolve a genuinely platform-dependent implementation transparently, preserving four-port behavior, without adding a runtime dependency unless the user changes that constraint.

### Rules for implementation and modifications

1. **No specific-input answer tables as shortcuts.** Do not add rules such as `if word == X: return Y` to manufacture desired output. General algorithms, published character/phoneme property tables, explicitly scoped catalogs, and properly sourced corpus counts are permitted. Existing user-facing override facilities and legacy behavior are part of the compatibility surface: do not silently remove or change them. Evaluate any exceptional linguistic evidence against this policy rather than calling it a general rule.
2. **Keep the existing conversion behavior stable.** Add analysis separately or behind explicit options. Preserve defaults, established pragmatic fallbacks, Vedic/Khoja handling, error contracts, exact-source recovery, and transliteration/transcription output unless the user separately authorizes a behavior change. Test against the current baseline, including smart and natural options.
3. **Implement every shipped feature in Python, JavaScript, Dart, and PHP.** Publish corresponding PHP changes and update the submodule pointer. Use shared input/expected-output fixtures as the contract; verify edge cases, Unicode handling, numeric behavior, and error semantics, rather than assuming syntactic ports are equivalent. A few successful parity vectors do not prove equivalence for all inputs.
4. **Do not change the roadmap's science, mathematical formulas, calculations, or algorithms.** Implement the written definitions as specified and check their primary sources before relying on disputed or under-specified linguistic examples. When a source or formula is ambiguous, record the evidence and uncertainty; do not silently substitute a different formula. Do not change the roadmap to conceal a mismatch.
5. **Treat text, sound, and presentation separately.** Analyze original Brahmic input for linguistic features, retain original code points alongside normalized layers, and declare the script, language, period, profile, unit, normalization, and conventions that are actually known. Do not infer a phonological contrast from a lossy rendering.
6. **Respect uncertainty and missingness.** Distinguish observed, not applicable, unavailable, and uncertain. A true observed zero is not missing data. Avoid zero denominators, fabricated defaults, unvalidated confidence, and using a script name as a language or pronunciation. The roadmap additionally requires appropriate observed-value evidence such as unit, numerator, denominator, coverage, and profile identity.
7. **No new runtime dependencies.** Use available language features, existing project dependencies, and properly licensed data. Confirm browser/web and PHP-without-optional-extension support where relevant. Development-only test tools already used by CI are separate from runtime dependencies.
8. **Source and validate.** Record original citations, version, license, provenance, method, verification status, and coverage for every linguistic rule, corpus, frequency list, and catalog entry. Use representative independent and held-out material where needed. No unsupported estimates, made-up pronunciations, or fabricated gold annotations. Review the DeepSeek suggestions as guidance, not verified specifications.
9. **Test behavior, not just matching ports.** Add hand-calculated cases, independent reference cases, malformed and empty input, division-by-zero cases, preservation and round-trip tests, and genuine cross-runtime fixtures. Round-trip success by itself does not establish linguistic correctness. Conformance examples are evidence, not a universal proof.
10. **Maintain this plan.** Change a status only when its named implementation and evidence exist in all four ports. Update the snapshot commits, CI evidence, explicit completed/remaining items, and checklist numerator. State any new limitation or behavior change prominently.

### Classifying reference data

The policy distinguishes what a table represents, not whether it contains entries:

- **A — forbidden shortcut:** an implementation-selected mapping from one specific input word or phrase directly to the desired conversion output, such as `if word == "Gandhinagar": return "गांधीनगर"`. Do not disguise such cases in a data file. Existing explicit user-provided overrides are a separate compatibility feature; retain their current behavior.
- **B — linguistic properties:** documented properties such as a phoneme's class or a convention-specific short/long vowel classification. Rules consume them across inputs. State the language, historical period and convention; apparent universality must be demonstrated.
- **C — formal catalogs:** cited definitions of meters or structural forms which a general matcher applies to newly analyzed input. Record the exact edition, variants and positional rules; an unverified illustrative meter pattern is not an authoritative definition.
- **D — corpus-derived data:** licensed and reproducible frequency counts, reference distributions or n-gram counts, accompanied by corpus composition, preparation, version and provenance. These are observations from a particular corpus, not universal linguistic facts. Probabilities estimated from counts may constitute a statistical model even without neural networks; report the estimation method and evaluation rather than claiming all counts are model-free.

The requested in-scope non-neural features are to be implemented in code using algorithms and, where needed, B/C/D reference data, without neural models or neural model training. This does not establish that every feature is already feasible at the required quality: access to reference data, independent annotations, platform support and validation remain necessary. Corpus counting and statistical fitting may themselves involve parameter estimation.

### Reusing existing conversion logic safely

First inspect existing implementations and tests in each port. Python entry points include `_fold_marked_base` and `_fold_precomposed` in `_forward.py` and `latn_iast_transcription.py`; schwa helpers such as `_allows_schwa_cluster` and `_should_keep_final_schwa` in `brahmic_to_latn_iast.py`; and the script configurations and direct conversion maps used by the forward and Devanagari/Gujarati converters. Existing Vedic and Khoja classifiers should also be inventoried. These are starting points for shared facts and regression cases, not automatically validated phoneme inventories or prosodic weights: a reader-oriented folding rule can intentionally discard distinctions. Review each fact against its source, language, period and analysis purpose before reusing or extracting it; preserve the existing public conversion behavior and test all four ports. Do not create an inconsistent second source of truth, but do not force a conversion table to answer a different scientific question either. New sourced sonority and inventory data, formal meter catalogs and corpus statistics remain to be curated.

### Exact-source metadata and transport

Existing standalone rendered strings can carry invisible Unicode TAG metadata. Systems that filter default-ignorable characters or otherwise edit text may remove or damage it, so test the actual transport path. The standalone `recover_embedded_exact_source` / `recoverEmbeddedExactSource` returns `None` / `null` when metadata is missing or invalid; exact and smart reverse APIs have their own documented behaviors, and smart conversion can fall back to canonical output. By contrast, `TransliterationResult.restore_original()` / `restoreOriginal()` returns the separately retained original from the envelope. Keep that envelope and transmit the original and rendered fields separately when exact recovery is required; use a lossless serialization and verify its round trip. JSON can carry separate fields, but is not immune to downstream alteration, and an `AnalysisResult` envelope is not yet implemented.

Do not conflate Unicode normalization with character filtering: NFKC/NFKD alone should not be claimed to strip TAG characters. For example, the current Python implementation preserved the sample tagged string and recovered its source through NFC, NFD, NFKC and NFKD in a local check. A separate operation such as [NFKC_Casefold](https://www.unicode.org/policies/stability_policy.html) removes default-ignorable code points; other sanitizers may also do so. Normalization may independently change source or visible code points, so preserve and test the original.

### Sources to investigate before curating rules

Use these as starting points, not as proof that a particular rule or catalog entry has already been verified. Record the precise edition, passage, interpretation and rights before implementation. Historical dating and variant meter definitions require verification; do not copy the example anuṣṭubh pattern or date from the AI response as established fact.

- Classical Sanskrit prosody: Piṅgala's *Chandaḥśāstra*, Kedārabhaṭṭa's *Vṛttaratnākara*, and Halāyudha's *Mṛtasañjīvanī*; consult Vedic-specific scholarship separately for Vedic chandas rather than projecting a classical catalog onto it.
- Hindi mātrā-chhand: Hindi Piṅgal references including *Bṛhad Piṅgal* and *Sārth Piṅgal*, with the author and edition verified for each citation. Gujarati prosody: R. V. Pathak's [*Bṛhat Piṅgaḷ* catalog record](https://bhavanslibrary.com/bib/512); verify individual patterns from the text.
- Arabic/Persian/Urdu aruz: the tradition attributed to al-Khalīl ibn Aḥmad; Frances Pritchett and Khaliq Ahmad Khaliq, [*Urdu Meter: A Practical Handbook*](https://www.franpritchett.com/00ghalib/meterbk/00_index.html), as a practical secondary reference. Match the convention to the actual text and supported script.
- Sanskrit saṃyoga and quantity: Pāṇini's *Aṣṭādhyāyī*, including [1.4.11](https://www.bhagavadgita.org.in/panini/1/4/11), together with relevant context and commentaries; do not assume a single sūtra completely specifies modern syllabification or every meter's closure policy.
- Hindi schwa: Manjari Ohala's [study of phonological variation](https://www.sciencedirect.com/science/article/pii/0024384177900250) and Narasimhan, Sproat and Kiraz's [Hindi schwa-deletion study](https://www.mpi.nl/publications/item59025/schwa-deletion-hindi-text-speech-synthesis). Gujarati grammar: George Cardona, [*A Gujarati Reference Grammar*](https://www.pennpress.org/9781512801217/a-gujarati-reference-grammar/). Consult relevant primary grammars and dialect evidence for each additional profile.

## Current implementation and evidence

### Complete for the narrowly named API checklists

| Deliverable | Checklist completion | What is actually implemented | Evidence and limitations |
| --- | --- | --- | --- |
| Original Unicode scalar inspection | **100% (1/1)** | `inspect_unicode_scalars` / `inspectUnicodeScalars` returns original input, scalar values and count; malformed scalar input yields unavailable with null derived fields. | `python/lipimala/text_inspection.py`, corresponding `javascript/src/text-inspection.js`, `dart/lib/text_inspection.dart`, `php/src/TextInspection.php`; their inspection tests. This is scalar inspection, not a linguistic syllable or akṣara count. |
| Unicode extended grapheme inspection | **100% (1/1)** | Unicode 18 grapheme clusters, original text and boundaries in scalar offsets; malformed input is retained with unavailable derived results. | Same files plus generated `grapheme-data` files and package Unicode licenses. Each port tests 853 official fixture cases and a long regional-indicator case. The test corpus is not proof for every possible sequence or future Unicode release. |
| Token TTR | **100% (1/1)** | Type/token ratio using exactly the supplied list of strings; empty input is unavailable. | `inspect_token_statistics` / `inspectTokenStatistics` and inspection tests in each port. No tokenizer, normalization, or profile inference is included. |
| Moving-average TTR | **100% (1/1)** | Sliding-window MATTR over caller-supplied tokens and a positive window; insufficient token count is unavailable. | `inspect_moving_average_ttr` / `inspectMovingAverageTtr` and inspection tests. No linguistic tokenization is supplied. |
| Token unigram entropy | **100% (1/1)** | Shannon entropy in bits for the supplied token frequencies, with a fixed-order binary64 logarithm approximation. Empty input is unavailable. | Inspection tests include 144 common binary64 parity vectors. Results are numerical approximations; tested parity is not a mathematical proof for all inputs or platforms. Conditional entropy, mutual information, JSD, Markov entropy and PPL remain separate unfinished work. |
| Other implemented token statistics | **100% (3/3)** | Hapax/dislegomena counts and reported ratios; Yule's K; Simpson concentration and diversity. Empty input and the single-token Simpson denominator are handled explicitly. | `inspect_token_statistics` / `inspectTokenStatistics` and corresponding tests. These are only three components of the much wider lexical list below. |
| Jaccard on supplied string units | **100% (1/1)** | Set intersection/union, score, and numerator/denominator; an empty union is unavailable. Inputs are compared as supplied without implicit Unicode normalization. | `python/lipimala/metrics/jaccard.py`, `javascript/src/metrics/jaccard.js`, `dart/lib/src/metrics/jaccard.dart`, `php/src/Metrics/Jaccard.php`; fixture `shared/tests/fixtures/metrics/jaccard.json` and port-local copies/tests. Callers supply units and normalization. |
| Four result-state constructors | **100% (1/1)** | Constructors for `observed`, `N/A`, `unavailable`, `uncertain`, with nullable reason; valid observed falsy values are retained. | `validation/semantics` in all four ports and semantics tests. These constructors alone do **not** complete the roadmap's cross-cutting evidence and result contract; see below. |

The published PHP functions use the `Lipimala\Validation` and `Lipimala\Metrics` namespaces. Python exposes snake_case and, for some existing inspection functions, camelCase aliases; JavaScript also exposes relevant aliases. Consult the source exports rather than assuming every spelling exists in every port.

### Partial groups with explicitly counted components

| Group | Completion | Implemented | Remaining |
| --- | --- | --- | --- |
| Five textual unit APIs | **40% (2/5)** | Scalar and extended grapheme inspection. | Dedicated akṣara segmentation, spoken syllabification, and mātrā/weight analysis. Existing grapheme clusters are not automatically akṣaras or spoken syllables. |
| Selected lexical measures | **33.33% (5/15)** | TTR; MATTR; hapax/dislegomena; Yule; Simpson. | MTLD; HD-D; voc-D; Maas; Herdan; Honoré; Zipf; Heaps; sophistication; diction. Each semicolon-separated item is one checklist item; the measures are not equally difficult. |
| Result-state framework | **33.33% (1/3)** | The four constructors exist. | Uniform adoption in all new quantitative/structural outputs; the complete per-observation evidence contract (unit, numerator, denominator, coverage and profile identity where applicable). Existing inspection APIs use their own `status` fields; Jaccard includes counts but not the entire evidence contract. |
| Original/normalized/reversible analysis layers | **0% (0/3)** for the *new analysis-layer deliverable* | Existing conversion code already has normalization options and exact-source envelopes/metadata. | A distinct diplomatic/normalized analysis layer; a monotonic source-to-analysis span map; composition/verification and atomic-group reordering. Existing source recovery is not proof of the new span invariant. |
| Sequence metrics named in Phase A | **0% (0/4)** | Jaccard above is a separate set metric. | chrF; BLEU; ROUGE; Self-BLEU. Specify reference, tokenization, parameters and undefined cases. |

### Work not yet implemented as dedicated roadmap subsystems

Each entry below is **0% (0/1) for the named deliverable**, unless its row explicitly states otherwise. Related legacy conversion behavior or a general-purpose language runtime function is not evidence that the complete deliverable exists.

#### Text units, phonology, and scripts — roadmap §§1.1–1.5 and 3.1–3.4

- **Akṣara FST:** Devanagari and Gujarati segmentation, boundaries and script-specific fixtures. 0%.
- **Spoken syllables and mātrā:** profile-driven syllabification, vowel quantity, closure, `M(w)`, light/heavy classification, uncertainty, and line/word boundaries. 0% for the dedicated analysis pipeline.
- **IPA and suprasegmentals:** IPA tokenizer, distinction between `/phonemic/` and `[phonetic]` notation, stress, length, boundaries, alternative readings and metadata. 0%.
- **Acoustic measures:** speaking rate, calibrated intensity, pauses, F0, breath groups and recording/alignment uncertainty. 0%. Input audio and validation data are prerequisites.
- **Sonority and phoneme profiles:** sourced per-language phoneme inventories, classes, ranks, permitted clusters and profile statistics. 0%.
- **Rule-based G2P and pronunciation analysis:** profile-aware rules, exception/evidence policy, ambiguity handling, and validation. 0% for a dedicated G2P engine. Existing romanization is not an IPA engine.
- **Weighted phonological edit distance and traceback:** costs, legal templates, explicit threshold and normalized distance. 0%.
- **Three-valued candidate decision:** pass when all licensed readings match, fail when none match, uncertain when they disagree. 0%.
- **Source-backed profile registry:** the requested Hindi, Sanskrit, Pali/Prakrit, Apabhramsha, Braj, Awadhi, Sadhukkari, Rajasthani, Bhojpuri, Maithili, Haryanvi, Bundeli, Magahi, Chhattisgarhi, Marathi, Konkani, Sindhi-Devanagari, Kashmiri-Devanagari, Nepali, Gujarati and listed Gujarati-variety profiles; Latin scheme profiles. 0% for the requested shared JSON registry and cited rule data. Existing Hindi/Gujarati/Sanskrit conversion options are related legacy behavior, not this registry.
- **Per-profile schwa, vowel weight and closure:** sourced rules, conjunct licensing, candidate readings, terminal lengthening, and uncertainty for extensions. 0% for the new analysis profiles. Do not overwrite existing Gujarati or Hindi conversion behavior with an unverified blanket no-op.
- **Cross-scheme collision resolver and trap catalog:** declared scheme, provenance, fallback and four-way analysis status for the roadmap's traps, including ZHA/ZHE, heavy YA, glottal stop/avagraha, Marwari DDA, implosives, candra vowels, Sāmaveda marks, nasalization, Vedic marks, Om, nuqta, Khoja signs and candrabindu. 0% for the dedicated catalog/resolver. Existing conversion maps and Vedic handling already cover some related cases; assess each before changing behavior.
- **Morphology and lexical strata:** explicit Hindi postpositions/compounds/reduplication, Gujarati morphology/echo words, Sanskrit sandhi/samāsa and ambiguity. 0% for a dedicated sourced analysis module. Existing readable-style heuristics are not a completed morphology analyzer.

#### Unicode layers and alignment — roadmap §§2.1–2.6

- **Analysis-specific UAX #15 pipeline and diplomatic layer:** separately retain original and normalized text with declared version, form and correspondence. 0% for the new integrated analysis pipeline; existing normalization in converters remains in use.
- **Mixed-script span model:** separate script/language/profile tags, script transitions, code-switch events and rates. 0%. Do not equate a script change with a language change.
- **Offset-divergence classifier:** the eight roadmap causes with evidence and distinct offset units. 0%.
- **Monotonic span alignment:** interval map, reverse mapping, composition, invariant verification, and ambiguity policy. 0%.
- **Atomic-group handling:** Vedic accent and Khoja post-vowel reordering tied to source spans. 0% for the new alignment subsystem; existing Vedic conversion support is separate.
- **Accessibility and logical reading-order metadata:** explicit source/normalized span metadata and assistive interpretation. 0% for the new analysis API.
- **UAX #9 bidi reorder:** N/A, excluded for this version. Preserve unknown/mixed input according to existing contracts.

#### Metrics and corpus analysis — roadmap §§4.1–4.5

- **Indic readability:** RH1, RH2, JUK, MCI with correctly scoped inputs and calibration. 0%. Hindi-only coefficients must not be presented as validated for Gujarati.
- **Latin readability:** FKGL, FRE, GFI, CLI, ARI, SMOG. 0%; specify language applicability and input definitions.
- **Lexical measures beyond the five groups listed above:** Ure lexical density, MTLD, HD-D, voc-D fitting, Maas, Herdan, Honoré, Zipf/Heaps, sophistication and diction. 0% for each remaining named item. Corpus-dependent measures need licensed and matched reference data.
- **Additional information theory:** conditional entropy, mutual information, JSD, surprisal/PPL, Markov transition entropy and weighted/smoothed distributions. 0% for each. The implemented unigram entropy is not a substitute.
- **Dispersion:** mean, median, population variance, CV and histogram entropy with edge cases. 0% for the new module.
- **Sequence metrics:** chrF, BLEU, ROUGE and Self-BLEU. 0% for each; learned metrics are excluded.
- **Vector and comparison measures:** cosine, comparator distance, bounded novelty, adjacent cohesion, and feature vectors. 0% for each.
- **Distinct-n, repeat rate and n-gram novelty:** 0% for each. Jaccard is already implemented separately.
- **Compression ratio and long-range estimators:** 0%. Define encoding, compression algorithm and cross-platform byte behavior before claiming parity.
- **Corpus and structure measures:** PMI, G² keyness, co-occurrence graphs, Louvain/other declared community analysis, Burrows' Delta, CSS, constraint information, precision@k and NDCG@k. 0% for each.
- **Reference statistics and corpora:** sourced frequency lists, matched normalization baselines, and provenance/license manifests. 0% for the requested new shared assets; do not claim they can be created without obtaining and validating data.

#### Validation and empirical evidence — roadmap §§5.1–5.4

- **Missing-data-safe aggregation and normalization:** observed applicable weights, the 70% threshold, mandatory constraints, fixed matched reference statistics, zero variance and transformations. 0%.
- **Gold corpus and split hygiene:** sourced/annotated datasets for schwa, syllables, mātrā and akṣara boundaries; license, authorship, period, source-level splits and leakage audit. 0% for the requested new gold corpus.
- **Inter-annotator reliability:** Cohen/weighted/Fleiss κ, Krippendorff α, Spearman ρ, Kendall τ, specified ICC and Bland–Altman; real independent annotation and documented run. 0% for the new requested modules/run.
- **Task accuracy:** exact and boundary matches, P/R/F1, confusion matrices, Brier score and calibration. 0% for the new evaluation module.
- **Inference:** document/author cluster bootstrap, paired permutation tests, effect sizes, Bonferroni and Benjamini–Hochberg. 0%.
- **Round-trip diagnostics:** explicit source/output comparison, loss classification, held-out and independent correctness checks. 0% for the new diagnostic module. Existing exact-source recovery and conversion tests are useful but do not establish linguistic correctness.

#### Supplementary structure and prosody requested in the discussion

- **Word, sentence and line counts; standalone character frequency:** 0% as the requested new Unicode-/policy-aware APIs. Existing token statistics accept caller-provided tokens; they do not supply sentence detection or a word-boundary tokenizer. A Unicode scalar is not a surrogate code point, so keep raw code-point and scalar definitions explicit.

- **Rhyme/radif/qafiya/refrain, anaphora, epistrophe and sound-pattern analysis:** 0% as dedicated analysis features. Prefix/suffix repetition can be computed exactly for the supplied tokenization, normalization, line/stanza boundaries and comparison policy; this yields structural candidates for radif, anaphora, epistrophe or refrain, not automatic proof that every formal convention is met. Rhyme, qafiya and matla require defensible end-sound and form evidence; spelling-only comparisons are heuristic. G2P can provide pronunciation candidates, but accuracy and ambiguity must be validated rather than assumed away.
- **Meter and form catalogs/matchers:** Sanskrit/Vedic vṛtta, Hindi mātrā-chhand, Gujarati forms and aruz/ghazal structures expressed in the supported scripts. 0% for the requested analysis layer. Source and validate each formal definition, its variants and applicability before encoding it; the example catalog in the external AI response is not itself verified.
- **Matla/maqta/takhallus, yati and enjambment:** 0% as dedicated features. A final couplet alone does not establish all properties of a maqta, and punctuation alone does not prove syntactic enjambment. A curated, sourced pen-name lexicon or explicitly supplied author/pen-name information can provide evidence for takhallus candidates, but a name match alone does not prove poetic use or exhaust all pen names. Without adequate evidence, report unavailable or uncertain rather than guessing. Report evidence and uncertainty for all such conclusions.
- **Language/dialect identification and corpus-derived diction:** 0% for the requested new subsystem. A corpus count table has dataset, domain and evaluation requirements; do not present inferred language, etymology or register as certain without evidence.

## Data and fixture status

The requested shared profiles, `shared/phonology`, trap catalogs, reference normalization statistics, frequency lists and annotated gold corpus have **not** been delivered. A pronunciation lexicon was also suggested in the scope; any such evidence must be sourced and used as explicitly declared linguistic data, not as a hidden input-to-transliteration-output shortcut, and unresolved readings must remain uncertain. Build them only with verifiable citations and redistribution rights. Record at least source, edition/version, language, script, period/dialect, rule or measurement, license, method, verification status, and examples. Avoid treating Unicode character names alone as pronunciation or duration evidence.

A shared Jaccard fixture exists under `shared/tests/fixtures/metrics/` and copies are used in the standalone packages, including the standalone PHP repository. The Unicode grapheme test and entropy vectors are also copied into each port's tests. Maintain their semantic identity across copies; the present CI runs port tests but does **not** independently prove all fixture copies remain identical or exhaustively enforce 1:1 behavior. Add an explicit drift/parity check when extending the fixture contract.

## Verification and continuation

At monorepo code commit `69bb117f6716cdf594fa5af9c5a983862bba64cf`, GitHub Actions run `46701081681` passed Dart, JavaScript, Python 3.12/3.13/3.14, and PHP 8.3/8.4/8.5. This is a historical snapshot; inspect the latest CI run after any change. The PHP CI jobs check out the submodule. Their environment enables `mbstring`, `json`, and `xml`; that run alone does not establish behavior with every optional PHP extension absent.

Typical checks, run from each package directory after installing its development dependencies:

```sh
# python/
make quality

# javascript/
npm run quality

# dart/
make quality

# php/
composer quality
```

Before implementing the next item: read its complete roadmap section and the related existing code and tests; identify any output compatibility risk; define explicit inputs, units, null/uncertain semantics and expected examples; implement and test the same contract in all four ports; synchronize PHP and the monorepo; inspect CI; then update this document. The dependency-driven order is foundation metrics and validation, text units, verified language profiles and phonology, trap analysis, metrics dependent on those units, alignment, and empirical validation. Do not mark a data-dependent phase complete using invented data or a shallow placeholder.
