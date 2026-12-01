# Post-1.2.1 implementation plan

**Snapshot:** 1 December 2026. This is a status report for the draft work, not a release announcement. The implementation snapshot is monorepo commit `69bb117f6716cdf594fa5af9c5a983862bba64cf`, whose `php` submodule points to PHP commit `623eeacd6ef883e700e2f92cc272fb90eba8816d`. Later commits can change this status; update this document whenever the implementation changes.

**Work location:** [monorepo PR #5](https://github.com/jayeshmepani/indic-script-converter/pull/5) and [PHP PR #1](https://github.com/jayeshmepani/indic-script-converter-php/pull/1), both on `feature/unicode-scalar-inspection`. Continue this work in these existing branches and PRs. The monorepo's `php` directory is a submodule: update and publish the PHP branch first, then update the monorepo gitlink to that PHP commit. Do not create a branch or PR per feature.

**Read next:** [future-roadmap.md](future-roadmap.md) contains the scientific, mathematical, linguistic, and architectural context, definitions, constraints, and formulas. This plan is a status and execution guide; it is not a replacement or a literal copy. The narrowed scope and exclusions in this document govern which parts of that broader roadmap to implement. See also [the root README](../README.md), [transliteration standards](../shared/specification/transliteration_standards.md), and [Unicode handling](../shared/specification/unicode_handling.md).

## How to read the percentages

A percentage is an **exact count of the explicitly named checklist items in that row**, not an estimate of lines of code, linguistic accuracy, effort, test coverage, or overall project completion. For example, 2/5 means that two of five listed components have the narrowly described implementation. A 100% row means its stated implementation checklist exists in the four ports and has tests; it is not proof of correctness on every input, full parity for all possible values, or completion of a wider roadmap section. Some entries are partial despite working code because metadata, source evidence, integration, or empirical validation is missing.

`0%` means no dedicated post-1.2.1 implementation for the specifically named deliverable was identified in this snapshot. Existing conversion routines may contain related behavior and must not be mistaken for a complete new analysis subsystem. In this status inventory, `N/A` means excluded from scope, not incomplete. In a runtime result, `N/A` instead means that a measure does not apply to the particular input or context; it does not mean the feature itself is excluded. Do not add these fractions together to produce an overall roadmap percentage: their units overlap and linguistic curation and validation are not equal-sized tasks.

## Scope and constraints

### In scope

- Latin representations already targeted by the project, including IAST, ISO 15919 profiles, Extended Indic/Ext-3, Hunterian, and plain/readable output; Devanagari including Extended, Extended-A and Vedic marks; Gujarati including Khoja signs.
- Analysis for those scripts: scalar, grapheme, akṣara, syllable and mātrā units; IPA and profile-dependent phonology; non-neural G2P, sonority, script-trap analysis, morphological context, historical and regional profiles; diplomatic/normalized layers, span alignment and mixed-script analysis; accessibility metadata.
- The applicable quantitative, information-theoretic, readability, lexical, corpus, reliability, inference and diagnostic features in roadmap Parts IV–V. Acoustic analysis is in scope when suitable aligned audio and calibration are available.
- Source-backed linguistic property tables, formal catalogs, frequency counts, evaluation data, and tests. Cite the source and license for each data asset and identify uncertainty and convention-specific interpretations.
- Preserve and improve the existing intentional pragmatic fallback policy across **all** conversions. Where an exact technical counterpart is absent, use the closest practical available representation under the applicable convention, while recording that an approximation is not an identity. Exact recovery may require a source envelope or metadata.

### Out of scope for this extension

- Adding pan-Indic scripts such as Bengali, Assamese, Odia, Gurmukhi, Tamil, Telugu, Kannada, or Malayalam; a full Perso-Arabic companion; and non-Indic script profiles. Existing Unicode grapheme support for other scripts is not a new transliteration profile.
- Bangla readability formulas RB1/RB2; UAX #9 bidi reordering for this version; neural G2P, neural language identification, embeddings, learned evaluation metrics, OCR/HTR, forced alignment, neural pitch, parsers, and other neural models. Existing handling of unrelated text must still be preserved; do not assert all input is LTR.
- Full dependency parsing. Dependency distance, clause density, or subordination measures may only be labeled as limited heuristics when actually implemented and supported; otherwise report unavailable/uncertain.
- Gujarati readability calibration is outside this version. Do not apply Hindi coefficients to Gujarati or assert a calibrated result without appropriate evidence.
- **Poetry and literary-form analysis: excluded (N/A), not 0% pending work.** This includes rhyme, radif, qafiya, refrain, anaphora, epistrophe and poetry-specific sound-pattern analysis; meter/form catalogs and matchers (including Sanskrit/Vedic vṛtta, Hindi mātrā-chhand, Gujarati meters, aruz and ghazal); and matla, maqta, takhallus, yati and enjambment. Language or dialect identification for poetry analysis is also excluded. Any future work on these belongs in a separate project.
- **Scope distinction:** linguistic syllables, mātrā/weight, IPA, sonority and phoneme statistics remain in scope for conversion and text analysis; they do not authorize poetry or meter identification. Script/language span identification, language/dialect evidence for mixed-script analysis, and corpus-derived lexical/diction measures remain in scope for the non-poetry uses requested here; report ambiguity and limitations.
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
- **C — formal catalogs:** cited definitions relevant to in-scope conversion and analysis, such as declared character classifications and script-trap specifications. General algorithms apply these to inputs; record the source, version and applicable convention. Poetry meter/form catalogs are excluded.
- **D — corpus-derived data:** licensed and reproducible frequency counts, reference distributions or n-gram counts, accompanied by corpus composition, preparation, version and provenance. These are observations from a particular corpus, not universal linguistic facts. Probabilities estimated from counts may constitute a statistical model even without neural networks; report the estimation method and evaluation rather than claiming all counts are model-free.

The requested in-scope non-neural features are to be implemented in code using algorithms and, where needed, B/C/D reference data, without neural models or neural model training. This does not establish that every feature is already feasible at the required quality: access to reference data, independent annotations, platform support and validation remain necessary. Corpus counting and statistical fitting may themselves involve parameter estimation.

### Reusing existing conversion logic safely

First inspect existing implementations and tests in each port. Python entry points include `_fold_marked_base` and `_fold_precomposed` in `_forward.py` and `latn_iast_transcription.py`; schwa helpers such as `_allows_schwa_cluster` and `_should_keep_final_schwa` in `brahmic_to_latn_iast.py`; and the script configurations and direct conversion maps used by the forward and Devanagari/Gujarati converters. Existing Vedic and Khoja classifiers should also be inventoried. These are starting points for shared facts and regression cases, not automatically validated phoneme inventories or phonological weights: a reader-oriented folding rule can intentionally discard distinctions. Review each fact against its source, language, period and analysis purpose before reusing or extracting it; preserve the existing public conversion behavior and test all four ports. Do not create an inconsistent second source of truth, but do not force a conversion table to answer a different scientific question either. New sourced sonority and inventory data, in-scope formal reference catalogs and corpus statistics remain to be curated.

### Exact-source metadata and transport

Existing standalone rendered strings can carry invisible Unicode TAG metadata. Systems that filter default-ignorable characters or otherwise edit text may remove or damage it, so test the actual transport path. The standalone `recover_embedded_exact_source` / `recoverEmbeddedExactSource` returns `None` / `null` when metadata is missing or invalid; exact and smart reverse APIs have their own documented behaviors, and smart conversion can fall back to canonical output. By contrast, `TransliterationResult.restore_original()` / `restoreOriginal()` returns the separately retained original from the envelope. Keep that envelope and transmit the original and rendered fields separately when exact recovery is required; use a lossless serialization and verify its round trip. JSON can carry separate fields, but is not immune to downstream alteration, and an `AnalysisResult` envelope is not yet implemented.

Do not conflate Unicode normalization with character filtering: NFKC/NFKD alone should not be claimed to strip TAG characters. For example, the current Python implementation preserved the sample tagged string and recovered its source through NFC, NFD, NFKC and NFKD in a local check. A separate operation such as [NFKC_Casefold](https://www.unicode.org/policies/stability_policy.html) removes default-ignorable code points; other sanitizers may also do so. Normalization may independently change source or visible code points, so preserve and test the original.

### Sources to investigate before curating rules

Use these as starting points, not as proof that a particular rule or catalog entry has already been verified. Record the precise edition, passage, interpretation and rights before implementation. The poetry catalogs and sources discussed earlier are outside this plan; verify the applicability of every source to the in-scope analysis before encoding a rule.

- Sanskrit saṃyoga and quantity: Pāṇini's *Aṣṭādhyāyī*, including [1.4.11](https://www.bhagavadgita.org.in/panini/1/4/11), together with relevant context and commentaries; do not assume a single sūtra completely specifies modern syllabification or every language profile's closure policy.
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

- **Indic readability:** RH1, RH2, JUK, and MCI (Mātrā Complexity Index, a readability metric) with correctly scoped inputs and calibration. 0%. Hindi-only coefficients must not be presented as validated for Gujarati.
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

#### Additional text analysis

- **Word, sentence and line counts; standalone character frequency:** 0% as the requested new Unicode-/policy-aware APIs. Existing token statistics accept caller-provided tokens; they do not supply sentence detection or a word-boundary tokenizer. A Unicode scalar is not a surrogate code point, so keep raw code-point and scalar definitions explicit.
- **Language/dialect identification and corpus-derived diction for non-poetry analysis:** 0% for the requested new subsystem. A corpus count table has dataset, domain and evaluation requirements; do not present inferred language, etymology or register as certain without evidence. Language identification for poetry analysis is excluded.

## Additional conversion and analysis requirements

These nine requirements follow a review of Sanscript, Vidyut, Skrutable, hindi-readability, and comparative testing practices involving tools such as Aksharamukha. They are in scope for the supported scripts and schemes, subject to the existing compatibility, uncertainty, evidence, and four-port rules. Item 7 (HRS) requires its sources and formula to be reconciled before implementation; the other eight are committed implementation targets subject to the same verification and compatibility requirements. **All are 0% (0/1) for the specific new deliverable described**, except where related existing functionality is explicitly identified. These statements do not change the formulas in [future-roadmap.md](future-roadmap.md), the no-neural-model boundary, or the poetry exclusions.

1. **Declared conversion loss and recovery.** Add evidence-backed, convention-specific scheme/profile metadata and conversion-pair diagnostics describing which distinctions may be retained or collapsed, and whether exact source recovery requires the source envelope or embedded metadata. Evaluate the source/target direction, input repertoire, normalization, options and requested notion of identity: no scheme is universally lossless for every possible text or phonetic distinction. Do not conflate visible conversion injectivity with the ability of a retained envelope to restore its original. Existing `TransliterationResult.rendering_is_injective`/`renderingIsInjective` is related, but is not the requested general per-profile/per-pair analysis. [Sanscript documentation](https://github.com/indic-transliteration/sanscript.js/) motivates the distinction; it is not proof of Lipimala's classification.
2. **Explicit schwa control.** Document and test an explicit, profile-aware opt-in control for the new analysis API. Existing `BrahmicSchwaDeletionPolicy` in Python includes `NONE`, `FINAL`, and `LANGUAGE`, with `LANGUAGE` as the readable-output option default; Latin transcription also has `enable_internal_schwa_syncope`. Inspect the other ports and direction-specific behavior before deciding whether any alias or boolean convenience is needed. Do not replace the richer policies, change defaults, or assume a toggle in one conversion direction means the same thing in another. [Sanscript's `syncope` option](https://github.com/indic-transliteration/sanscript.js/) is an API comparison, not a behavior specification for Lipimala.
3. **Caller-designated protected spans.** Provide an opt-in way to preserve or skip explicitly marked input spans during transliteration and/or analysis, with the chosen behavior stated separately for each operation. Define delimiters or structured spans, escaping and literal delimiters, nesting/unclosed markers, Unicode-scalar offsets, metadata, and source/target alignment. Existing defaults and literal text must remain unchanged. [Sanscript's escape conventions](https://github.com/indic-transliteration/sanscript.js/) are examples, not a mandate to reserve those tokens by default.
4. **Scheme and script detection.** Add optional span-aware script identification and Latin-scheme candidates, with explicit evidence, unknown/ambiguous cases and mixed-script handling. ASCII text can fit multiple schemes; never silently infer a scheme as certain. Publish numerical confidence only if calibrated and validated on held-out data; otherwise return candidates or uncertainty. Corpus n-grams are optional statistical evidence subject to provenance and evaluation, not a required shortcut. [Vidyut's documentation](https://vidyut.readthedocs.io/en/latest/api.html#vidyut.lipi.detect) describes a heuristic first-match detector, not a calibrated confidence score.
5. **Sanskrit sandhi and compound splitting.** Build an opt-in, non-neural, rule-based candidate generator with a sourced lexicon where appropriate, explicit competing analyses, source boundaries and uncertainty; validate on independently annotated, licensed data. Examples supplied in discussion are not automatically verified splits. [Skrutable's own description](https://skrutable.info/help) says its split-words feature uses neural-network models: it demonstrates the use case, but its neural implementation is excluded here. Do not claim a rule-only implementation will achieve equivalent accuracy without evaluation.
6. **Conjunct and virāma statistics.** Report raw virāma counts and, separately, a precisely defined conjunct-bond or conjunct-cluster count and denominator, with script and segmentation policy. A virāma is not automatically one orthographic conjunct: terminal virāmas, multiple consonants, join controls and malformed sequences require handling. Any virāma-per-akṣara or per-syllable statistic must be labeled as its own measure, not silently substituted into an established readability formula. In the [hindi-readability source](https://github.com/Erprabhat8423/hindi-readability/blob/main/hindi_readability/script.py), the public density is conjunct bonds per 100 words, while the HRS calculation uses conjunct bonds per word.
7. **Hindi Readability Score (HRS), pending source reconciliation.** Investigate an opt-in Hindi-only HRS separately from RH1/RH2/JUK/MCI, retaining the exact published definitions, preprocessing and scoring version once reconciled. The [hindi-readability README](https://github.com/Erprabhat8423/hindi-readability) and executable formula include a `−70 × conjuncts per word` term that was absent from the proposed equation. Its `formulas.py` top-level derivation text also lists different coefficients from the executable function. The [paper record](https://zenodo.org/records/20522230) reports results for a 49-sentence dataset; these are the authors' reported findings, not independent proof of broad generalization or Lipimala accuracy. Review the actual paper, code version, dataset, data rights, denominators, clipping, and evaluation methodology before choosing a definition. Its vowel-sign-based “matra complexity” must not be silently equated with the roadmap's heavy/classified-syllable MCI. Where inputs or evidence are insufficient, report unavailable or uncertain; do not substitute Gujarati coefficients.
8. **Auditable measure results.** Extend each new readability and lexical result with its actual raw counts, numerator, denominator, units, normalization/tokenization, profile, coverage and relevant evidence; include formula version and undefined cases. A ratio such as TTR has a numerator and denominator; a multivariate score such as HRS needs its constituent counts and terms rather than a fictional single numerator. Existing four-way constructors and some current counts are partial foundations, not full adoption. Follow the project's missing-data rule rather than copying another package's zero-denominator defaults.
9. **Published accuracy and parity report.** Build reproducible per-conversion-direction and per-port reports with versioned inputs, reference provenance and license, applicable schemes/options, held-out independent ground truth, denominator, disagreement examples, and uncertainty. Measure agreement with reference implementations separately from accuracy against independently verified ground truth; identify differing conventions and pragmatic fallbacks. Add fixture drift checks and avoid interpreting cross-port agreement or round-trip recovery as proof of linguistic correctness. [Vidyut's documentation](https://vidyut.readthedocs.io/en/latest/lipi.html) is a source of testing ideas, not a transferable accuracy result for Lipimala.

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
