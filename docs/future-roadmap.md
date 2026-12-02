# `lipimala` — Scientific, Mathematical & Linguistic Roadmap

**Scope:** Post-1.2.1 conceptual, mathematical, and linguistic specification for Latin, Devanagari, and Gujarati conversion, phonological analysis, and quantitative text measurement
**Status:** Architectural & Linguistic Specification (non-breaking to existing default conversions)

---

## Implementation Scope

The supported conversion and linguistic-analysis domain is Latin (IAST, ISO 15919, Extended Indic, Hunterian, and plain/readable representations), Devanagari (including Extended, Extended-A, and Vedic signs), and Gujarati (including Khoja signs). Text units, IPA and rule-based phonology, syllable weight, language and period profiles, morphology, Unicode normalization and grapheme segmentation, mixed-script spans, reversible alignment, non-neural quantitative metrics, and scientific validation are within this domain. Syllable weight is general phonological analysis; poetry, literary-form and meter identification are not included.

The following are excluded from the present implementation scope: new pan-Indic or non-Indic conversion profiles; a full Perso-Arabic transliteration or linguistic profile; UAX #9 bidirectional reordering; Bangla readability models; Gujarati-specific readability calibration; full dependency parsing; neural models, neural embeddings, neural G2P or language identification, neural or learned model-based evaluation metrics, OCR/HTR, forced alignment, and neural pitch estimation. Poetic rhyme, meter and form analysis are outside the library's scope. Existing unknown or mixed-script input must remain preserved according to the selected conversion policy. Identification of an unsupported script span does not imply support for transliterating or linguistically analyzing that span.

Acoustic measures require suitable aligned audio and calibration; corpus-based measures require the relevant licensed, matched reference data. When evidence or a denominator is unavailable, report the corresponding result as unavailable or uncertain rather than inventing a value. Gujarati readability must not use Hindi coefficients as a substitute for independent validation. Limited syntactic heuristics must be labeled as such. Count-based statistical methods are permitted when their provenance and evaluation are disclosed; neural models remain excluded. No new runtime dependencies are introduced; existing Dart Unicode dependencies remain permitted. Formulas and examples presented for excluded domains below are retained as scientific reference and are not implementation requirements.

---

## Executive Overview

`lipimala` performs deterministic script conversion and transliteration across **Latin** (strict IAST, ISO 15919, Extended Indic, Hunterian, and natural readable romanization), **Devanagari** (including Extended, Extended-A, and Vedic Extensions), and **Gujarati** (including Khoja Arabic-transliteration signs).

**Intentional Pragmatic Fallbacks:** Across all lipimala conversions, including transliteration, transcription, and conversion between writing systems, when a source element has no exact one-to-one technical counterpart in the target representation, the conversion deliberately uses the closest practical equivalent or sequence available for the relevant language, convention, and context. This design applies across scripts and representations. Practical approximations support usable output while preserving the distinction between correspondence and exact identity. Existing fallback mappings remain stable, and exact source recovery can retain distinctions that the visible output cannot represent.

Moving beyond pure text-to-text transliteration requires grounding future capabilities in six formal scientific, mathematical, and linguistic foundations:

1. **Textual-Unit Separation, IPA Phonology, Syllabification & Quantitative Weight** — cleanly separating Unicode scalar code points, extended grapheme clusters, written _akṣaras_, spoken syllables, consonant conjuncts, IPA phonetic/phonemic layers, sonority structure, grapheme-to-phoneme resolution, and quantitative syllable weight.
2. **Script Integrity, Normalization Boundaries, Mixed-Script Spans & Reversible Alignment** — preserving original scripts, diplomatic readings, and accessibility reading order untouched while maintaining independent normalized, code-switched, or phonological layers linked back via a reversible, monotonic span correspondence.
3. **Morphology, Lexical Semantics, Orthographic Traps & Multi-Script Reference** — cataloging cross-scheme Latin collisions, non-1:1 Unicode extensions, Indo-Aryan etymological/case strata, and intra-Devanagari and Gujarati profiles, with explicit boundaries for unsupported scripts.
4. **Quantitative Linguistics, Readability, Information Theory & Corpus Statistics** — documenting Indic and Latin-script readability models, lexical richness and scaling laws, Shannon information theory, sequence-evaluation metrics, and syntactic/corpus statistics.
5. **Scientific Measurement, Reliability & Validation Rigor** — establishing four-way value semantics, gold-corpus hygiene, inter-annotator agreement statistics, cluster-level inference, and round-trip diagnostic discipline.
6. **Staged Conceptual Expansion & Linguistic Guarantees** — organizing additive capabilities without altering established conversion behavior.

---

## Summary Matrix

| Pillar                                                   | Core Problem Addressed                                                                                                     | Compatibility Principle                                                                             | Conceptual Stage     |
| -------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- | -------------------- |
| **1. Text Units, IPA, Sonority & Syllable Weight**       | Separates scalars, graphemes, _akṣaras_, spoken syllables, conjuncts, IPA segments, sonority structure, and weight         | Purely additive analysis built on original script text; never replaces or alters conversion outputs | Near-Term            |
| **2. Script Integrity, Code-Switching & Span Alignment** | Preserves diplomatic originals and maps normalized, mixed-script, or phonological outputs back to exact source positions   | Opt-in correspondence alongside unchanged default conversion output                                 | Near-Term            |
| **3. Morphology, Script Traps & Multi-Script Profiles**  | Disentangles script family, language, dialect, historical period, etymological stratum, and romanization convention        | Opt-in regional/historical profiles preserve existing Hindi, Gujarati, and Sanskrit behavior        | Medium- to Long-Term |
| **4. Quantitative Linguistics & Information Theory**     | Provides formal readability, lexical richness, entropy, sequence similarity, and corpus statistics anchored on exact units | Language- and corpus-calibrated descriptive measures; never conflated with universal quality scores | Medium-Term          |
| **5. Measurement Semantics & Empirical Validation**      | Enforces explicit uncertainty handling, inter-annotator agreement, held-out corpus splitting, and calibrated evaluation    | Prevents silent zero-substitution, data leakage, and unverified heuristic assumptions               | Cross-Cutting        |

---

## Part I — Textual Units, Phonology, Syllabification & Quantitative Weight

### 1.1 Explicit Separation of Textual Units

In Indic writing systems, character counts, visual rendering order, grapheme clusters, orthographic blocks, spoken syllables, and phonological weights are distinct quantities with no general one-to-one identity between $N_{\mathrm{codepoint}}$, $N_{\mathrm{grapheme}}$, $N_{\text{akṣara}}$, and $N_{\mathrm{syllable}}$:

| Unit                                       | Symbol                   | Linguistic & Unicode Definition                                                                                                  | Attested Examples                                                                                                                    |
| ------------------------------------------ | ------------------------ | -------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| **Unicode Code Points (Scalars)**          | $N_{\mathrm{codepoint}}$ | Individual Unicode scalar values in logical encoded sequence                                                                     | `कि` / `કિ` $= 2$ (`क`/`ક` + dependent `ि`/`િ`); `अग्र` $= 4$ (`अ`, `ग`, `्`, `र`)                                                     |
| **Extended Grapheme Clusters**             | $N_{\mathrm{grapheme}}$  | User-perceived grapheme cluster boundary per Unicode Standard Annex #29                                                          | `कि` / `કિ` $= 1$; `क्` / `ક્` $= 1$; `कमल` $= 3$; `अग्र` $= 2$ (`अ`, `ग्र`)                                                             |
| **Written _Akṣaras_ (Orthographic Units)** | $N_{\text{akṣara}}$      | Orthographic block consisting of an independent vowel or a consonant/conjunct with its inherent or dependent vowel and modifiers | `कमल` $= 3$ (`क`, `म`, `ल`); `अग्र` $= 2$ (`अ`, `ग्र`)                                                                                 |
| **Spoken / Phonological Syllables**        | $N_{\mathrm{syllable}}$  | Phonological syllables determined by language, historical period, and schwa-realization rules                                    | Modern Hindi `कमल` $= 2$ (_ka-mal_); Sanskrit / Awadhi `कमल` $= 3$ (_ka-ma-la_); `अग्र` $= 2$ (_ag-ra_)                               |
| **Quantitative Weight (_Mātrā_)**          | $M(w)$                   | Sum of syllable duration weights using light (_Laghu_, $1$, $\mid$ / $L$) and heavy (_Guru_, $2$, $S$ / $G$) units               | Modern Hindi `कमल` (_ka-mal_) $= L + G = 3$; `प्रेम` (_prem_) $= G = 2$; `आत्मा` (_āt-mā_) $= G + G = 4$; `अग्र` (_ag-ra_) $= G + L = 3$ |

#### Why Visual Order and Lossy Romanization Cannot Drive Linguistic Analysis

1. **Logical vs. Visual Order:**
   In Devanagari `कि` and Gujarati `કિ`, the short vowel sign (`ि` / `િ`) renders visually _before_ the consonant even though Unicode encodes it logically _after_ the consonant (`क + ि` / `ક + િ`). Encoded length, visual position, and phonological structure must therefore never be conflated.
2. **Evidence Erasure in Lossy Transcription:**
   **Transliteration** (reversible or systematic grapheme mapping), **transcription** (sound representation), and **natural romanization** (reader-oriented plain spelling) serve different functions. Whenever a rendering merges short and long vowels (_a/ā_), dental and retroflex stops (_t/ṭ_), sibilants (_ś/ṣ_), or nasalization contrasts (_anusvāra_ vs. _candrabindu_), downstream phonological or structural analysis cannot reliably reconstruct those contrasts from the lossy rendering alone.

**Governing Principle:** Any linguistic, syllabic, or weight inspection must operate directly on the original Brahmic script (with any normalization kept separate), never on lossy plain-Latin or Hunterian text.

---

### 1.2 International Phonetic Alphabet (IPA) & Suprasegmental Layer

Whenever pronunciation—rather than orthographic spelling—is analyzed, sound representations must be separated from grapheme transliteration using the **International Phonetic Alphabet (IPA)**:

- **Phonemic vs. Phonetic Notation:** Distinguish underlying contrastive **phonemes** enclosed in slashes (`/ /`) from surface **phonetic realizations** enclosed in square brackets (`[ ]`), recording dialect, reference dictionary, and competing attested variants.
- **Core Structural Symbols:** Mark primary stress (`ˈ`), secondary stress (`ˌ`), segmental length (`ː`), and explicit syllable boundaries (`.`).
- **Suprasegmental Features:** Pitch, intonation, juncture, vowel length, and prominence operate above individual segments and must be represented separately from segmental grapheme inventories.
- **Rhythm Timing:** Classifications such as stress-timed, syllable-timed, and mora-timed rhythm describe empirical linguistic _tendencies_, not categorical physical laws.

#### Acoustic Phonetics from Aligned Audio

Measure speaking rate ($\text{syllables/s}$ with and without pauses; $\text{words/min}$), pause duration distribution, fundamental frequency $F_0$ median and range in semitones:

$$
12\log_2(f/f_{\mathrm{ref}})
$$

intensity ($\mathrm{dB}$) under calibrated recording, and breath-group lengths, explicitly annotating performance errors and alignment uncertainty.

---

### 1.3 Mathematical Model of Quantitative Syllable Weight

For a phonological word or segment $w$ decomposed into spoken syllables $s_1, s_2, \dots, s_n$, quantitative duration weight is computed at the syllable—not character—level via:

$$
M(w)=\sum_{i=1}^{n}\min\left(2,\,v(s_i)+C(s_i)\right)
$$

**Mātrā Counting Algorithm (_Laghu_ vs. _Guru_):**

1. **Laghu (Short, $1$ Mātrā, $\mid$ / $L$):** Short (_hrasva_) vowels (`अ, इ, उ, ऋ`) and consonants with short vowels (`क, कि, कु`), giving base vowel weight $v(s_i)=1$.
2. **Guru (Long, $2$ Mātrās, $S$ / $G$):**
    - Long (_dīrgha_) vowels and diphthongs (`आ, ई, ऊ, ए, ऐ, ओ, औ`), giving base vowel weight $v(s_i)=2$.
    - Syllables closed by consonantal _anusvāra_ (`ं`/`ં`) or _visarga_ (`ः`/`ઃ`) under the selected profile; vowel nasalization (_candrabindu_) is distinct.
    - A short vowel _preceding_ a consonant conjunct (_saṃyuktākṣara_) typically becomes _Guru_ when closed under the selected tradition (e.g., in `अग्र`, `अ` becomes $2$ mātrās).
    - An end-of-utterance or end-of-line short vowel counts _Guru_ only where the specific convention licenses it.

Where:

- **Base Vowel Quantity $v(s_i)\in\{1,2\}$:**
    - **Regional & Historical Extensions:** Extended characters such as Awadhi `ऄ`, Devanagari `ऎ/ॆ`, `ऒ/ॊ`, `ऍ/ॅ`, `ऑ/ॉ`, Marathi `ॲ`, Bihari/Kashmiri `ॳ/ऺ`, `ॴ/ऻ`, `ॵ/ॏ`, `ॶ/ॖ`, `ॷ/ॗ`, Eastern Hindi `ꣾ/ꣿ`, and Gujarati `ઍ/ૅ`, `ઑ/ૉ`, or Khoja _maddah_ `ૼ` do **not** have universal vowel durations inferable from Unicode character names or cross-script shape similarity. In particular, a Gujarati vowel sign cannot be used to infer the duration of a corresponding Devanagari vowel without checking language, date, and convention. When no verified profile applies, such syllables must be marked _uncertain_ or _unclassified_ rather than coerced.

- **Positional / Closure Adjustment $C(s_i)\in\{0,1\}$:**
    - $C(s_i)=1$ only when syllable $s_i$ is closed by consonantal context (via explicit _virāma_, language-governed schwa deletion, a following consonant conjunct, or consonantal _anusvāra_/_visarga_) or another licensed weight adjustment; otherwise, $C(s_i)=0$.

- **Binary Saturation at $2$:**
  The $\min(2, v(s_i)+C(s_i))$ bound ensures that no syllable receives weight above $2$ under a binary light/heavy profile; a consonant cluster or coda does not add an extra unit to an already heavy syllable.

- **Illustrative Quantitative Calculations:**
    - **Modern Hindi & Sanskrit Words:** `प्रेम` (_prem_, long/closed) $= G = 2$; `कमल` (_ka-mal_ in modern Hindi) $= L + G = 3$ (not automatically three written syllables); `आत्मा` (_āt-mā_) $= G + G = 4$ (not $5$); `अग्र` (_ag-ra_) $= G + L = 3$.
    - **Historical Awadhi Word-Level Calculation:** For `श्रीगुरु चरन सरोज रज, निज मनु मुकुरु सुधारि। बरनउँ रघुबर बिमल जसु, जो दायकु फल चारि॥`, one conventional word-level annotation yields: `श्रीगुरु` ($4$) $+$ `चरन` ($3$) $+$ `सरोज` ($4$) $+$ `रज` ($2$) $= 13$; `निज` ($2$) $+$ `मनु` ($2$) $+$ `मुकुरु` ($3$) $+$ `सुधारि` ($4$) $= 11$; `बरनउँ` ($4$) $+$ `रघुबर` ($4$) $+$ `बिमल` ($3$) $+$ `जसु` ($2$) $= 13$; `जो` ($2$) $+$ `दायकु` ($4$) $+$ `फल` ($2$) $+$ `चारि` ($3$) $= 11$ (total $= 48$; word-level annotation is not an independent phonological recording, and modern pronunciation alters the counts).
    - **Gujarati Phrase Calculation:** For `મારું ઘર` (_mā-rũ ghar_), one simple quantity profile gives $G\ G\ G$ (long vowels and closed _ghar_), total $= 6$, noting that nasalization of a vowel alone is not an extra mātrā and alternative dialect realizations must be compared.
    - **Perso-Arabic Phonological Unit Calculation (reference only):** In a selected reading, `نہ` `/na/` is short $L$, `دل` `/dil/` is heavy $G$, and `میں` `/mẽː/` is $G$, yielding $L\ G\ G$.

- **Boundary & Realization Constraints:**
    1. **Nasalized Open Vowels (_Candrabindu_ vs. _Anusvāra_):** Nasalized open vowels do not automatically become heavy; _candrabindu / anunāsika_ (`ँ`/`ઁ`) must remain distinct from _anusvāra_ (`ं`/`ં`).
    2. **Word-Initial Conjuncts:** A word-initial conjunct does not itself add weight. Whether it closes the final short open vowel of a preceding word depends on an explicit word-boundary sandhi policy.
    3. **Terminal Lengthening:** End-of-utterance or end-of-line optional lengthening is profile-specific and must not be assumed by default.
    4. **Phonological Ambiguity:** When alternative dialect or historical realizations disagree on vowel quantity or schwa retention, the analysis must preserve uncertainty rather than fabricating a single deterministic weight.
    5. **Three-Way Quantity in Perso-Arabic Phonological Traditions (reference only):** Unlike binary light/heavy Brahmic weight, Perso-Arabic traditions distinguish **short** (`مختصر`), **long** (`بلند`), and **overlong** (`کشیدہ`, long vowel + consonant, e.g., `دوست`, `عشق`) syllables, where an overlong syllable may have a context-specific realization (not always forced to a single fixed decomposition) alongside licensed vowel elision (_isqāt_) and liaison (_wasl_) preserved as annotated transformations.

---

### 1.4 Sonority Sequencing, Phoneme Profiles & Grapheme-to-Phoneme (G2P) Resolution

Moving from orthography to principled phonological segmentation requires explicit phoneme-level modeling rather than orthographic heuristics:

- **Sonority Sequencing & Cluster Modeling:** Assign language-specific ordinal sonority ranks to phonemes, then count sonority rises and falls across syllable positions and identify cluster violations against a declared syllable-structure profile. Vowel quality and consonant-cluster complexity are strictly descriptive phonological properties, not intrinsic aesthetic scores.
- **Phoneme Profile Statistics:** Compute sound-inventory statistics strictly over IPA or a declared phonemic inventory—never over raw letters:
    - Relative phoneme and natural-class frequencies: $\frac{\text{phoneme or class count}}{\text{total classified phonemes}}$.
    - Vowel-to-consonant ratio: $V/C$ ($C\gt 0$).
    - Plosive, fricative, and sibilant densities, alongside empirical entropy of phoneme frequencies.
- **Dictionary + G2P Resolution & Homograph Disambiguation:** For phonological conversion, combine curated pronunciation lexicons with grapheme-to-phoneme (G2P) fallback for out-of-vocabulary (OOV) words, part-of-speech-sensitive homograph disambiguation, and historical phonological evidence. For Indic scripts, this requires orthography-to-phonology rules incorporating language-specific schwa handling, syllabification, and quantity rather than raw vowel-sign counting.

#### Weighted Phonological Edit Distance & Traceback Algorithm

Edit distance is the minimum number of insertions, deletions, and substitutions needed to transform one sequence into another. For weighted phonological sequence comparison, compute:

$$
\frac{\text{weighted phone edit distance}}{\text{maximum length}}
$$

with explicit substitution weights, threshold, and validation. Across candidate pronunciation paths and legal templates, compute minimum weighted edit cost while retaining traceback; label strict compliance only when $\text{cost} = 0$ under the licensed template. A heuristic tolerance (e.g., one substitution) is not evidence of a legal substitution.

#### Three-Valued Decision Rule Across Candidate Pronunciations

When evaluating a target phonological or structural pattern across all plausible pronunciations of a word or utterance:

- Zero distance ($\text{cost} = 0$) indicates an exact match to an authorized pattern.
- If **all** plausible pronunciations match, record a **pass**.
- If **none** match, record a **failure**.
- If plausible pronunciations **disagree**, retain **uncertainty** rather than collapsing to a single arbitrary guess or treating arbitrary substitutions as authorized licenses.

---

### 1.5 Language & Historical Period Effects on Schwa & Vowel Quantity

Because script identity does not determine phonological realization:

- **Modern Hindi:** Word-final and selected medial inherent vowels undergo schwa deletion (`कमल` → _ka-mal_, $2$ spoken syllables; `प्रेम` → _prem_, $1$ closed syllable).
- **Sanskrit, Pali, Prakrit, Apabhramsha, Braj Bhasha & Awadhi:** Historical and classical Indo-Aryan varieties retain written short vowels that Modern Hindi deletes. For example, in classical Awadhi forms such as `श्रीगुरु चरन सरोज रज, निज मनु मुकुरु सुधारि। बरनउँ रघुबर बिमल जसु, जो दायकु फल चारि॥`, words like `चरन`, `मनु`, `मुकुरु`, `सुधारि`, `बरनउँ`, `रघुबर`, `बिमल`, `जसु`, `दायकु`, and `चारि` retain their short vowels (`मनु` $= 2$ syllables, `मुकुरु` $= 3$ syllables). Processing historical Indo-Aryan texts under Modern Hindi schwa deletion distorts both pronunciation and syllable structure.
- **Gujarati:** Standard orthography follows _Sārth Gujarati Joḍaṇīkoś_ (_સાર્થ ગુજરાતી જોડણીકોશ_) for short and long `િ/ી` and `ુ/ૂ`, _joḍākṣara_ conjuncts, `શ/ષ/સ`, retroflex `ળ`, context-dependent _anusvāra_, and _candrabindu_ where used. Although historical short/long `i` and `u` spellings do not generally mark a phonemic vowel-length contrast in modern spoken Gujarati (whereas orthographic/quantity conventions preserve distinctions as in `મારું ઘર`), Hindi spelling and schwa-deletion rules must never be substituted for Gujarati.

---

#### Explicit Schwa-Realization Controls

Expose language- and profile-aware schwa realization as an explicit analysis policy, distinguishing retention, final deletion, and language-governed deletion where applicable. Retain the existing conversion options and their defaults; a new convenience control must not silently replace a more expressive policy or assume that syncope has identical semantics in every conversion direction. Each result must record the selected profile, policy, and unresolved pronunciations.

---

## Part II — Script Integrity, Unicode Normalization, Mixed-Script Spans & Reversible Alignment

### 2.1 The Script Integrity Principle & Unicode Standard Pipeline

A core requirement for faithful multilingual text processing is **Script Integrity**:

1. **Preserve Original Text:** Retain every original script (Devanagari, Gujarati, Perso-Arabic, historical, and mixed-script text), line breaks, and meaningful typography verbatim.
2. **Separate Analysis Layers:** Any normalized, transliterated, or phonological representation must be maintained separately from the original display text and linked back through a **reversible span map**.
3. **Unicode Standard Pipeline:**
    - **Normalization (UAX #15):** Retain raw source scalars; apply NFC when canonical-equivalence alignment is appropriate (noting Unicode composition exclusions such as Devanagari _nuqta_ characters `U+0958–U+095F`, which decompose to `base + U+093C` and do not recompose in NFC); apply NFD only for declared decomposition; use NFKC/NFKD only when compatibility folding is explicitly safe, because compatibility normalization can erase meaningful orthographic distinctions.
    - **Grapheme & Control Integrity (UAX #29):** Segment extended grapheme clusters per UAX #29 without mistaking them for spoken syllables; preserve `ZWJ` (`U+200D`), `ZWNJ` (`U+200C`), Combining Grapheme Joiner (`U+034F`), variation selectors (`U+FE00–U+FE0F`, `U+E0100–U+E01EF`), and combining marks when meaningful.
    - **Mixed-direction text:** Preserve unsupported or mixed-direction input according to the chosen policy; UAX #9 reordering is outside the present implementation scope.

---

### 2.2 Diplomatic Transcription vs. Normalized Analysis & Philological Uncertainty

For historical, archival, and digitized texts, orthographic processing must explicitly separate philological preservation from analytical normalization:

- **Witness & Edition Identity:** Identify the source edition, manuscript witness, and period before applying normalization rules.
- **Diplomatic vs. Normalized Layer:** Retain a **diplomatic transcription** (preserving historical spellings, scribal variants, and original punctuation) separately from an analysis-only **normalized text**, aligning variants explicitly rather than overwriting the source.
- **Lexical & Historical Anchoring:** Verify historical readings against primary historical dictionaries (such as Monier-Williams, Platts, native historical lexicons, the Oxford English Dictionary, Bosworth–Toller, and the Middle English Dictionary) rather than relying solely on modern spellcheckers.
- **OCR, Handwriting & Emendation Uncertainty:** Explicitly annotate OCR errors, handwriting ambiguity, and conjectural emendations rather than silently normalizing them away. Period anachronism can only be assessed relative to an explicitly chosen historical stage.

---

### 2.3 Mixed-Script & Code-Switching Span Model

Real-world South Asian and multilingual text frequently mixes Devanagari, Gujarati, Perso-Arabic, and Latin within the same sentence or phrase. Accurate processing requires an explicit span model:

- **Independent Language & Script Assignment:** Assign **language** and **script** independently per span. Never infer language or pronunciation from script alone.
- **Valid Mixed Registers:** Treat Hinglish, Roman Urdu, Gujarati-English, and transliterated Hindi as legitimate linguistic registers—never as orthographic errors merely for lacking diacritics or mixing scripts.
- **Borrowings vs. Code-Switches:** Distinguish established lexical borrowings/loanwords from genuine code-switches under an explicit policy, identify matrix-language syntax where defensible, inspect grammatical agreement across switch boundaries, and mark ambiguous or uncertain tokens explicitly.
- **Separate Script-Transition Tracking:** Report script-change transitions (e.g., Devanagari → Latin → Devanagari) separately from language-switch rates, because a script transition can occur within a single language (e.g., Hindi in Devanagari followed by transliterated Hindi in Latin) and a language switch can occur within a single script.

#### Protected Spans & Scheme Identification

Support caller-designated spans that are preserved during conversion or excluded from analysis under an explicit, opt-in policy. Define source intervals in Unicode scalar coordinates, conversion versus analysis behavior, literal marker escaping if textual markers are offered, malformed or unclosed markers, and interaction with normalization, alignment, and exact-source recovery. Default conversion must continue to treat existing input literally.

Provide optional script identification and scheme candidates for individual spans. Script identity, language identity, and Latin scheme are separate observations: a shared Latin string can be valid under several schemes. Preserve unknown and ambiguous outcomes and the supporting evidence; report numerical confidence only when it is calibrated on appropriate held-out data. Any corpus-based n-gram evidence requires disclosed provenance and evaluation. Detection must not silently replace an explicitly selected scheme.

#### Formal Code-Switch Rate

Report language-span proportions and quantify language alternation over comparable adjacent pairs (retaining loanwords and ambiguous tokens as policy-defined classes):

$$
\text{switch rate} = \frac{\text{adjacent pairs with different languages}}{\text{comparable adjacent pairs}}
$$

---

### 2.4 Eight Linguistic & Orthographic Causes of Non-1:1 Offset Divergence

Naive character-index alignment fails between Brahmic scripts and Latin transliteration or normalized representations for eight structural reasons:

| #   | Linguistic / Unicode Phenomenon                     | Illustrative Example                                         | Why 1:1 Indexing Breaks                                                                                                             |
| --- | --------------------------------------------------- | ------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------- |
| 1   | **Conjuncts & Digraph Correspondences**             | `क्ष` (`क + ् + ष`) ↔ `kṣa` / `ksha`; `ख` ↔ `kha`              | A single consonant or multi-scalar conjunct maps to multi-character Latin sequences and vice versa                                  |
| 2   | **Inherent Vowel Insertion & Schwa Deletion**       | `क` → `ka`; Modern Hindi `कमल` → `kamal`                     | Inherent `a` is unwritten in Brahmic scripts, inserted in canonical transliteration, and selectively elided in natural romanization |
| 3   | **UAX #15 Normalization Deltas**                    | `क़` (`U+0958`) ↔ `क + ़` (`U+0915 + U+093C`)                  | Source scalar counts change during canonical decomposition before conversion occurs                                                 |
| 4   | **Dependent Signs & Post-Vowel Modifiers**          | `कि` (`क + ि`) → `ki`; Khoja Gujarati `કુ૽` (`ક + ુ + ૽`) → `qu` | Post-vowel modifiers (`U+0AFD–U+0AFF`, `ૼ`, `ૺ`) retroactively modify the preceding consonant or vowel reading                        |
| 5   | **Vedic Accent Attachment Asymmetry**               | Brahmic `क॑` / `कि॑` ↔ Latin `ká` / `kí`                       | Brahmic Vedic svara marks (`॑`, `॒`, `᳚`) attach after the full cluster, whereas Latin accents attach directly to the vowel            |
| 6   | **Syllable-Contact & Suffix-Boundary Length Rules** | `गांधीनगर` → `gandhinagar`; Gujarati `-માં`, `-થી`             | Natural romanization adjusts vowel length based on coda weight, nasal closure, and suffix boundaries                                |
| 7   | **Word-Level Overrides & Whitespace Collapse**      | `ॐ` ↔ `om`; collapsed spacing runs                           | Multi-scalar whitespace collapses and lexicalized words map holistically                                                            |
| 8   | **Non-Printing Source-Preservation Metadata**       | Plane-14 Tag sequences (`U+E0001–U+E007F`)                   | Invisible metadata trailers extend the raw output sequence without adding visible text                                              |

---

### 2.5 Mathematical Properties of Reversible Span Alignment

To preserve exact traceability without offset drift across multi-stage transformations (Source → Normalized Layer → Phonological Annotation → Target Script/Romanization):

1. **Unicode Scalar Coordinates:** Express all span intervals over **Unicode scalar code points** rather than visual display positions or encoding-specific byte/surrogate lengths, ensuring mathematical invariance across all environments.
2. **Monotonic Partition Invariant:** Every visible span maps a half-open source scalar interval to a half-open target scalar interval in strictly non-decreasing order; concatenating visible target spans reproduces the visible converted text verbatim, and concatenating source spans reproduces the original text verbatim.
3. **Atomic Grouping of Reordered Marks:** When Vedic pitch marks or post-vowel Khoja modifiers shift relative position across scripts (e.g., `कि॑` ↔ `ki` + combining acute, `કુ૽` ↔ `qu`), the entire _akṣara_/cluster is grouped into a single atomic span so intervals never cross or invert.
4. **Elided Elements & Metadata Isolation:** Deleted schwas and collapsed whitespace map either to empty target intervals or within the bearing _akṣara_ interval so no source character is orphaned; non-printing metadata trailers are isolated into a separate trailing metadata span outside the visible partition.
5. **Associative Multi-Pass Composition:** Rather than guessing alignments via post-hoc text comparison, each deterministic transformation step composes its monotonic interval mapping associatively with the preceding step.

---

### 2.6 Accessibility & Logical Reading-Order Metadata

Structured script conversion and text analysis should preserve accessibility alongside visual fidelity:

- **Logical Reading Sequence:** Preserve a coherent screen-reader sequence that explicitly communicates structural and line/paragraph boundaries, alongside alternative reading-path descriptions for spatial or tabular text layouts.
- **Explicit Language & Script Metadata:** Attach language and script tags to each run so assistive technologies can select appropriate pronunciation engines and handle reading order.
- **Typographic Respect:** Support user-selectable spacing and scale without presuming a single universal dyslexia-friendly typeface or silently stripping meaningful source typography.

---

## Part III — Morphology, Lexical Semantics, Orthographic Traps & Multi-Script Linguistic Reference

### 3.1 Governing Cross-Script Principles & Latin-Scheme Collisions

1. **“Brahmic” names a script family, not one universal alphabet or one-to-one transliteration table.**
2. **No Single Universal Latin Alphabet:** Basic English uses 26 letters (`A–Z`, `a–z`), but there is no single complete Latin alphabet across all languages; language-specific orthographies add letters, digraphs, diacritics, and historical forms. IAST is a defined scholarly Sanskrit/Prakrit convention, not an enumeration of all Latin characters.
3. **Counterparts vs. Identities:** Regional and historical extensions do not always have one-to-one cross-script mappings. A counterpart is a correspondence supported for a stated sound, language, or transliteration convention; shared structural function does not make two characters identical.
4. **Unicode Names Are Not Phonetic Values:** Unicode character names alone do not establish pronunciation or Latin transliteration (for example, `U+0904` Devanagari Letter Short A is documented for short _e_ in Awadhi and specific scholarly transliterations, not short _a_; similarly, `oe`, `ooe`, `aw`, `ue`, `uue` in Unicode names are character labels rather than IPA transcriptions).
5. **Grapheme Correspondence vs. Pronunciation Key:** Standard transliteration tables (e.g., _t/ṭ_, and conjunct sequences `क्ष` = _kṣa_, `ज्ञ` = _jña_, `त्र` = _tra_, `श्र` = _śra_) encode **letter correspondences**, not universal pronunciations across every language using the script (for instance, `ज्ञ` has sharply distinct spoken realizations across Sanskrit, Hindi, Marathi, and Gujarati). Displayed conjunct shapes also vary by typeface and orthographic convention.
6. **Cross-Scheme Latin Collisions:** The exact same Latin sequence maps to different Indic characters under different standards—making an explicit convention declaration mandatory:

| Latin Sequence | IAST / ALA-LC Sanskrit Value         | ISO 15919 Value                                | Analytical Caution                                                             |
| -------------- | ------------------------------------ | ---------------------------------------------- | ------------------------------------------------------------------------------ |
| `ṛ`            | Vocalic `ऋ` / `ઋ`                    | Retroflex flap `ड़` (`ड + ़`) / `ડ઼`              | Never infer vocalic vs. consonantal value from bare `ṛ` without scheme context |
| `ḷ`            | Vocalic `ऌ` / `ઌ`                    | Retroflex lateral `ळ` / `ળ`                    | Distinct from vocalic `l̥` in ISO 15919; lateral vs. vocalic must never merge   |
| `ḻ`            | Retroflex lateral `ळ` / `ળ` (ALA-LC) | Retroflex approximant `ऴ` (Tamil/Malayalam)    | Scheme-dependent lateral distinction                                           |
| `e` / `o`      | Standard Sanskrit/Prakrit `ए` / `ओ`  | Short `ऎ` / `ऒ` (with `ē` / `ō` for `ए` / `ओ`) | Do not mix one scheme's vowel values with another scheme's diacritics          |
| `k͟h`, `ġ`, `ẏ` | Outside classical Sanskrit IAST      | `ख़` (`/x/`), `ग़` (`/ɣ/`), `य़` (YYA)            | Language- and scheme-specific extensions; retain original script               |

Use **IAST** for scholarly Sanskrit, **ISO 15919** for systematic Indic transliteration, **Harvard-Kyoto** or **ITRANS** for ASCII representation, and **Hunterian** or a declared natural romanization profile for reader-oriented output.

---

#### Declared Conversion Loss & Source Recovery

Describe preservation and loss relative to a declared source and target scheme, direction, input repertoire, normalization, options, and the distinctions being measured. Scheme metadata and conversion diagnostics should identify representable distinctions, collisions, and intentional pragmatic fallbacks without declaring a scheme universally lossless. Visible-output injectivity and exact restoration using a separately retained source or valid metadata are distinct properties. When evidence does not support a definitive classification, report the classification as unavailable or uncertain.

---

### 3.2 Character-Level Script Traps & Non-1:1 Extensions

Devanagari-to-Gujarati pragmatic fallback examples include `ॽ` → `ઽ`, `ऄ` → `અ`, and `ॸ` → `ડ`.

Detailed character-level distinctions across Devanagari, Gujarati, and Latin extensions prevent silent corruption:

| Character / Set                                 | Devanagari                       | Gujarati            | Linguistic, Unicode & Analytical Constraint                                                                                                                                                                      |
| ----------------------------------------------- | -------------------------------- | ------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Avestan ZHA / ZHE**                           | `ॹ` (`U+0979`)                   | `ૹ` (`U+0AF9`)      | Paired by Unicode for Avestan transliteration (`/ʒ/`); not a classical IAST letter; Latin rendering varies by Avestan convention                                                                                 |
| **Heavy YA (`JJYA`)**                           | `ॺ` (`U+097A`)                   | No 1:1 counterpart  | Documented as an affricated glide; no universal Gujarati or IAST counterpart; use IPA only when articulation is attested                                                                                         |
| **Glottal Stop vs. Avagraha**                   | `ॽ` (`/ʔ/`) vs. `ऽ`              | `ઽ` (avagraha only) | Gujarati `ઽ` is a Sanskrit elision sign; its use as the pragmatic fallback for `ॽ` does not make the two signs identical; transliterated avagraha (`'`) remains distinct from quotation punctuation                              |
| **Marwari DDA**                                 | `ॸ` (`U+0978`, `/ɖ/`)            | `ડ` (sound-level)   | Preserves historical Marwari contrast between `ॸ` (`/ɖ/`) and `ड` (`/ɽ/`); ordinary `ડ` cannot by itself preserve that two-way contrast                                                                          |
| **Sindhi Implosives**                           | `ॻ, ॼ, ॾ, ॿ`                     | No 1:1 counterparts | Represent IPA `/ɠ/`, `/ʄ/`, `/ᶑ/` (also transcribed `/ɗ/`, varying from dental to retroflex by dialect), and `/ɓ/`; ordinary `ગ, જ, ડ, બ` are not implosives                                                     |
| **Candra vs. Short E/O & Marathi Candra A**     | `ऍ/ॅ`, `ऑ/ॉ`; `ऎ/ॆ`, `ऒ/ॊ`; `ॲ`    | `ઍ/ૅ`, `ઑ/ૉ`         | `ऍ/ॅ` (`ઍ/ૅ`, `/æ/`) and `ऑ/ॉ` (`ઑ/ૉ`, `/ɔ/`) are distinct from short `ऎ/ॆ` and `ऒ/ॊ` (`ĕ`/`ŏ`); Marathi `ॲ` (ISO 15919 `ê`, `/æ/`) is not a Unicode crosswalk to `ઍ`                                               |
| **Sāmaveda Combining Digits vs. Numerals**      | `꣠–꣩` vs. `०–९`                    | `૦–૯` (cardinals)   | `꣠–꣩` are combining cantillation signs, **never** cardinal digits; script-specific cardinal digits (`०–९`, `૦–૯`) are numeric transcription and should be converted only under explicit policy                     |
| **Devanagari Extended Nasalization Signs**      | `ꣲ–ꣷ`                            | Broad `ઁ` / `ં` only  | Encode recitational/Vedic nasal distinctions that are not 1:1 replacements with ordinary Gujarati `ઁ` or `ં`                                                                                                       |
| **Shared Vedic Marks & Sāmavedic Recitation**   | `॑` (`U+0951`), `॒` (`U+0952`), `᳚` | Reused directly     | `U+0951`/`U+0952` are validly shared across Devanagari, Gujarati, and Latin texts; plain-text accent glyphs are convention-dependent, and Sāmavedic _sāman/gāna_ melody is not recoverable from plain text alone |
| **Om Sign vs. Ordinary Syllable Sequence**      | `ॐ` (`U+0950`)                   | `ૐ` (`U+0AD0`)      | Conventionally romanized _oṃ_; do not conflate the dedicated sign with an ordinary vowel-nasal sequence unless the edition or policy permits it                                                                  |
| **Precomposed vs. Decomposed _Nuqta_ Forms**    | `क़..य़` (`U+0958–095F`)           | `base + ઼`           | Precomposed _nuqta_ characters decompose under UAX #15 and do not recompose in NFC; retain actual source sequence whenever bibliographic or orthographic identity matters                                        |
| **Gujarati Khoja Arabic-Transliteration Signs** | Functional analogues only        | `ૺ ૻ ૼ ૽ ૾ ૿`             | Ismaili Khoja Arabic-transliteration signs (`sukun`, `shadda`, `maddah`, three-dot/circle/two-circle nuktas), not general Gujarati spelling; values depend on the declared Arabic convention                     |

---

### 3.3 Morphological & Lexical Strata Governing Schwa Retention & Word Boundaries

Accurate word boundary detection, schwa retention, _nuqta_ preservation, and romanization depend directly on lexical origin and morphological structure:

1. **Etymological & Lexical Strata:**
    - **Hindi / Gujarati Vocabulary Strata:** Distinguish **Tatsama** (direct Sanskrit borrowings such as `अग्नि`), **Tadbhava** (historically evolved forms such as `आग`), **Deshaj** (indigenous regional lexicon), and **Perso-Arabic / European loans**. These strata govern schwa retention, conjunct licensing, and _nuqta_ contrast (`क़ ख़ ग़ ज़ ड़ ढ़ फ़`).
    - **Comparative Register Strata:** Analogous etymological strata govern register and orthography in other languages (e.g., Latinate vs. Germanic vocabulary in English, or Sanskrit vs. Tamil strata in Malayalam).

2. **Hindi Grammatical & Postpositional Structure:**
    - **Split Ergativity & _Kāraka_ Postpositions (_Vibhakti_):** Ergative `ने` typically marks agents of perfective transitive clauses (with verb agreement often tracking an unmarked object rather than the ergative subject), alongside `को` (accusative/dative), `से / द्वारा` (instrumental), `के लिए` (dative), `से` (ablative), `का / की / के` (inflected genitive), `में / पर` (locative), and `हे / अरे / ओ` (vocative).
    - **Compound Predicates & Auxiliaries (_Sahāyak Kriyā_):** Vector/auxiliary verbs (`होना, रहना, चुकना, सकना, पाना, लगना, देना, लेना, जाना`) form multi-word compound predicates whose morphological boundaries affect word-level phonological analysis.
    - **Expressive Reduplication:** Hindi onomatopoeia and reduplications (`खट-खट`, `धीरे-धीरे`, `चम-चम`).

3. **Gujarati Inflection, Case & Reduplication:**
    - **Case & Postpositional Roles:** Agent/ergative (`unmarked` or `-એ`, e.g., `રામે લખ્યું`), object/recipient (`-ને`, `તેને આપો`), instrument/source (`-થી`, `દ્વારા`, `પેનથી લખો`), inflected possessive (`નો / ની / નું / ના`, `રામનું ઘર`), location (`માં`, `પર`, `ઘરમાં`, `ટેબલ પર`), companion (`સાથે`, `મિત્ર સાથે`), and vocative (`હે પ્રભુ!`), following Cardona's reference grammar of Gujarati.
    - **Pronouns & Three Grammatical Genders:** Inclusive `આપણે` vs. exclusive `અમે`; honorific `તમે` vs. familiar `તું`; three grammatical genders—masculine (`પંખો`), feminine (`ખુરશી`), and neuter (`પુસ્તક`)—with agreement depending on inflection class rather than uniform adjective inflection.
    - **Echo Formations:** Gujarati echo reduplication (`ચા-બા`, `રોટલી-બોટલી`), structurally distinct from Hindi reduplication patterns.

4. **Sanskrit _Sandhi_ & _Samāsa_ Compounds:**
    - Six classical compound types—_tatpuruṣa_ (dependent), _karmadhāraya_ (descriptive subtype), _dvigu_ (numeral-headed), _dvandva_ (coordinative), _bahuvrīhi_ (exocentric/external referent), and _avyayībhāva_ (indeclinable)—interact with internal/external _sandhi_ across morpheme boundaries; school classifications in modern Hindi do not always coincide with Pāṇinian categories.

5. **Minimal Pairs & Lexical-Collision Taxonomy:**
    - **Phonological Minimal Pairs & _Yugma Śabda_:** Pairs differing by a single vowel length or consonant contrast—such as Hindi/Sanskrit `अनल` (fire) vs. `अनिल` (wind), `कुल` (clan) vs. `कूल` (riverbank), or English _ship / sheep_ and _bat / pat_—demonstrate why lossy vowel-length or place-of-articulation merging introduces semantic collisions.
    - **Form-Sound-Meaning Relations:** Distinguish **homophones** (same sound, different spelling and meaning), **homographs** (same spelling, different meaning, potentially different sound), **homonyms** (same sound and spelling, unrelated meaning), **heteronyms** (same spelling, different sound and meaning—critical for G2P disambiguation), **polysemy** (same form, related senses, e.g., _anekārthaka_ `कनक`), **paronyms** (similar form/sound, different meaning), **capitonyms** (case-sensitive meaning change), **heterographs**, **false friends** across languages (e.g., Hindi `कमरा` vs. English _camera_), and **etymological doublets**.

---

#### Sandhi & Compound Candidate Analysis

Provide opt-in, non-neural Sanskrit sandhi and compound analysis using source-backed rules and, where appropriate, licensed lexical evidence. Preserve source boundaries, derive candidate splits, and return competing readings and uncertainty rather than forcing a single answer. Validate rule coverage and candidate selection against independently annotated material, with the applicable language, period, and convention identified. This analysis must not change existing conversion output.

---

### 3.4 Intra-Devanagari & Gujarati Linguistic Profiles

Even within Devanagari and Gujarati, distinct languages, dialects, and historical periods obey incompatible orthographic and phonological rules that must not be collapsed into one generic Hindi or Gujarati model:

| Language / Variety                                                                             | Orthographic, Phonological & Script Considerations                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| ---------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Standard Hindi (Khari Boli)**                                                                | Central Hindi Directorate standard orthography: `कि/की`, `में/मैं`, `है/हैं`; _candrabindu_ (`ँ`) vs. _anusvāra_ (`ं`); _panchamakshar_ vs. _anusvāra_; _visarga_ (`ः`); _virāma_ (`्`); _nuqta_ consonants (`क़ ख़ ग़ ज़ ड़ ढ़ फ़`); _danda_ (`।`) and double _danda_ (`॥`) or modern punctuation; modern medial/final schwa deletion                                                                                                                                                                                                                               |
| **Sanskrit**                                                                                   | Pāṇinian morphology, eight case categories, three numbers and genders, sandhi, _samāsa_, _avagraha_ (`ऽ`), _visarga_, _anusvāra_; full inherent-vowel retention; Vedic pitch accents (`॑ ॒ ᳚` and Devanagari Extended `꣠–꣩`, `ꣲ–ꣷ`) vs. classical conventions; preservation of manuscript readings                                                                                                                                                                                                                                                       |
| **Pali / Prakrit / Apabhramsha**                                                               | Middle Indo-Aryan morphology and historical spelling; explicit variety identification (_Māhārāṣṭrī_, _Śaurasenī_, _Māgadhī_, _Ardhamāgadhī_); **do not Sanskritize Pali** and **do not evaluate or pronounce Apabhramsha by Modern Hindi norms**                                                                                                                                                                                                                                                                                                    |
| **Braj Bhasha, Awadhi, Sadhukkari / Sant Bhasha**                                              | Historical and regional verbal endings (e.g., `-au/-ai` in Braj), mixed multilingual vocabulary, manuscript variants; Awadhi short _e_ (`ऄ`, `U+0904`); retention of historical short vowels (`मनु`, `मुकुरु`, `सुधारि`, `बरनउँ`) without Modern Hindi schwa deletion                                                                                                                                                                                                                                                                                     |
| **Rajasthani (Dingal / Pingal), Bhojpuri, Maithili, Haryanvi, Bundeli, Magahi, Chhattisgarhi** | Regional morphology, honorifics, oral forms, and alternative spellings; Marwari `ॸ` (`/ɖ/`) distinct from `ड` (`/ɽ/`); Bihari and Eastern Hindi extensions `ॳ/ऺ`, `ॴ/ऻ`, `ॵ/ॏ`, and `ꣾ/ꣿ` (short _aĭ_)                                                                                                                                                                                                                                                                                                                                                |
| **Gujarati, Kathiawari / Saurashtri, Kutchi**                                                  | _Sārth Gujarati Joḍaṇīkoś_ spelling; _hrasva/dīrgha_ `િ/ી` and `ુ/ૂ`; _joḍākṣara_ conjuncts; `શ/ષ/સ`; retroflex `ળ` (distinct from vocalic `ઌ`); breathy voiced consonants (`ઘ, ઝ, ઢ, ધ, ભ`); three grammatical genders; `-ūṃ, -ē, -ō` inflectional endings; context-dependent _anusvāra_ and _candrabindu_; candra `ઍ/ૅ` (`/æ/`) and `ઑ/ૉ` (`/ɔ/`); absence of _shirorekha_; Modi-influenced historical forms; Khoja Arabic-transliteration signs (`U+0AFA–U+0AFF`); Kutchi as a distinct variety; **never substitute Hindi spelling or schwa rules** |
| **Marathi / Konkani**                                                                          | Case and gender agreement, honorifics, and dialectal variation; Devanagari vs. historical **Modi** script, and **Konkani's multiple scripts**; Devanagari Candra A (`ॲ`, `U+0972`, ISO 15919 `ê`, phonetic `/æ/` where attested—visually related to `अ + ॅ`, not a cross-script identity with Gujarati `ઍ`)                                                                                                                                                                                                                                          |
| **Sindhi / Kashmiri / Nepali (Devanagari side)**                                               | Script and dialect selection: Sindhi Devanagari implosives (`ॻ` `/ɠ/`, `ॼ` `/ʄ/`, `ॾ` `/ᶑ/` or `/ɗ/`, `ॿ` `/ɓ/`) vs. Perso-Arabic Sindhi; Kashmiri Devanagari vowel extensions (`ॳ–ॷ`) vs. Perso-Arabic Kashmiri; Nepali Devanagari morphology and vowel/schwa patterns                                                                                                                                                                                                                                                                             |

---

### 3.5 Pan-Indic Script Checklists — Reference Only

These script-specific checklists are not conversion or analysis implementation requirements for the present scope.

1. **Bengali / Assamese / Odia (Unicode `U+0980`, `U+0B00`):**
    - **Script & Orthography:** Language-specific consonants and conjuncts, vowel signs, _virāma_/_hasanta_, **Assamese `ৰ` and `ৱ`**, _danda_ and modern punctuation.
    - **Morphology & Register:** Bengali **সাধু / চলিত (_sadhu/chalit_)** register distinction, nominal classifiers, and inflections; Odia and Assamese distinct sound systems, conjunct behavior, and inflections.
    - **Phonological & Readability Constraints:** Distinct syllabic/weight groupings rather than Hindi schwa/mātrā defaults; independent Bangla prose readability calibration (`RB1`, `RB2`).

2. **Punjabi — Gurmukhi & Shahmukhi (Unicode `U+0A00` + Perso-Arabic):**
    - **Gurmukhi Orthography:** **Addak** (`ੱ`, geminating the following consonant), dual nasalization signs (**bindi** and **tippi**), **pairin** subscript letters, and tone-related orthography.
    - **Phonology & Dialect:** Lexical tone correlated with historical voiced aspirates, gender agreement, and dialectal variation; **Shahmukhi** follows separate Perso-Arabic conventions rather than Gurmukhi mapping rules.

3. **Dravidian Scripts — Tamil, Telugu, Kannada, Malayalam (Unicode `U+0B80`, `U+0C00`, `U+0C80`, `U+0D00`):**
    - **Shared Script Checklist:** **Pulli / virāma**, explicit **short vs. long vowel signs** (notably short `e/o` vs. long `ē/ō`), **historical Grantha letters in Tamil**, complex **conjuncts**, **Malayalam atomic _chillus_**, and distinct punctuation and pronunciation rules.
    - **Tamil:** Literary vs. colloquial diglossia, morphophonemic sandhi, retroflexion, and Tamil-specific consonant inventory. In classical Tamil grammatical analysis (_Tolkāppiyam_), structural segmentation follows a native hierarchy **`eḻuttu` (orthographic letter) → `acai` (`nēr` / `nirai` syllabic-weight units) → `cīr` (grouped unit)**, which does not map one-to-one onto Indo-Aryan _akṣara_/_mātrā_ counts.
    - **Telugu:** Agglutinative inflection, sandhi, classical vs. colloquial morphology.
    - **Kannada:** Classical vs. modern morphology, sandhi, and regional dialect variation.
    - **Malayalam:** Sandhi, conjuncts and _chillus_, register differences, and distinct Sanskrit and Tamil lexical strata.

---

### 3.6 Architectural Boundary for Unvocalized Perso-Arabic Scripts — Reference Only

A full Perso-Arabic profile is outside the present scope. Unsupported spans may be identified and preserved without implementing conversion or linguistic analysis of those spans.

_(Urdu, Shahmukhi Punjabi, Arabic-script Sindhi, Perso-Arabic Kashmiri, Arabic, Persian, Ottoman Turkish)_

- **Script & Orthographic Features:**
    - Right-to-left bidirectionality (**UAX #9**), distinguishing underlying Unicode script from calligraphic style (_Nastaliq_).
    - _Izāfat_ (_ezāfe_), _hamza_, _tashdid_ (gemination), _chhoti ye_ (`ی`) vs. _badi ye_ (`ے`), _do-chashmi he_ (`ھ`), _noon-e-ghunna_ (`ں`), _he_ variants, _alif_, Arabic/Persian vs. Urdu _ya_/_kaf_ code-point distinctions, and Persian ZWNJ conventions.
    - **Optional short vowels** (_zabar, zer, pesh_), word-boundary behavior, Arabic root-pattern morphology, and Persian enclitics/light verbs.
- **Why Perso-Arabic Must Remain Separate from Deterministic Brahmic Conversion:**
  Unlike Devanagari and Gujarati—where vowel identity and inherent-vowel rules are encoded directly in the written characters—unvocalized Perso-Arabic texts omit optional short vowels. Reliable transliteration or syllabic decomposition therefore requires tokenization, _izāfat_ recognition, pronunciation lexicons or G2P models, and enumeration of legal phonological realizations, rather than deterministic grapheme-to-grapheme Brahmic rules. Within the Brahmic domain, `lipimala` handles Perso-Arabic loans only where they have already been adapted into Brahmic orthography (Devanagari _nuqta_ letters and Gujarati Khoja signs `U+0AFA–U+0AFF`).

---

### 3.7 Comparative Non-Indic Writing Systems & Segmentation Context — Reference Only

These comparative profiles are outside the present conversion and linguistic-analysis scope.

When multilingual corpora intersect with non-Indic writing systems—especially where historical Latin diacritics or cross-script segmentation norms interact with transliteration—the following script-specific linguistic properties apply:

| Writing System / Tradition           | Orthographic & Structural Segmentation Considerations                                                                                                                                                                                                       |
| ------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Historical Latin / English**       | Historical letters (`þ`, `ð`, `æ`, yogh `ȝ`, long `ſ`), historical `u/v` and `i/j` conventions, scribal abbreviations, historical punctuation, and diplomatic vs. modernized editions                                                                       |
| **Other Latin, Greek & Cyrillic**    | Language-specific diacritics (accents, tildes, umlauts), capitalization and punctuation conventions; Greek **polytonic vs. monotonic** orthography; Russian **`ё`** and historical spelling                                                                 |
| **Japanese**                         | Mixed **kana/kanji** and _okurigana_; **mora** segmentation (treating small kana combinations, long vowels, geminate `っ`, and moraic nasal `ん` as distinct timing/structural units)                                                                       |
| **Korean**                           | **Hangul** composed syllable blocks vs. constituent **Jamo** decomposition, optional **Hanja**, word spacing, and speech-level/particle morphology                                                                                                          |
| **Chinese (Classical / Modern)**     | **Traditional vs. simplified** character sets, word segmentation without inter-word spaces, and historical phonological categories rather than modern Mandarin pronunciation alone                                                                          |
| **Romance, Germanic & Turkic Notes** | French mute _e_, liaison, and elision by period; Spanish/Italian _sinalefa_/_synaloepha_ and stress rules; German/Russian lexical stress and palatalization; Turkish agglutination, vowel harmony, and modern Latin vs. Ottoman Perso-Arabic script history |

---

## Part IV — Quantitative Linguistics, Readability, Information Theory & Corpus Statistics

### 4.1 Indic Readability & Syllable-Weight Distribution Models

Accurate orthographic and phonological segmentation directly underpins quantitative Indic readability and complexity research. The Hindi and Bangla prose readability models (Sinha, Sharma, Dasgupta & Basu, COLING 2012) require exact counts of visual units, spoken syllables, and consonant conjuncts:

$$
RH1=-2.34+2.14AWL+0.01PSW
$$

$$
RH2=0.211+1.37AWL+0.005JUK
$$

**Bangla models (reference only; not implementation requirements):**

$$
RB1=-5.23+1.43AWL+0.01PSW
$$

$$
RB2=1.15+0.02JUK-0.01PSW30
$$

Where:

- $\mathrm{AWL}$ is mean visual units per word using the study's segmentation.
- $\mathrm{PSW}$ is the count of words with more than two syllables; $\mathrm{PSW}_{30}$ is $\mathrm{PSW}$ normalized to $30$ sentences.
- $\mathrm{JUK}$ is the consonant-conjunct count normalized to $50$ sentences: $\mathrm{JUK}=50\times\frac{\text{conjunct count}}{\text{sentence count}}$ (do not substitute percentages or raw $\mathrm{JUK}$).

**Illustrative Calculation:** $\mathrm{AWL}=3$, $\mathrm{PSW}=20$, $25$ sentences, and $10$ conjuncts give $\mathrm{JUK}=20$, $\mathrm{RH1}=4.28$, and $\mathrm{RH2}=4.421$.

**Empirical Scope & Mathematical Guardrails:**

- Calibrated on prose excerpts of $400\text{–}1000$ words (validation $\mathrm{RMSE}$ for $\mathrm{RH1}/\mathrm{RH2}$: $1.04/0.81$; for $\mathrm{RB1}/\mathrm{RB2}$: $0.85/1.13$); these are study-specific readability estimates rather than universal grade equivalents or validated short-text scores.
- Avoid applying Hindi coefficients unchanged to Gujarati, Marathi, Sanskrit, or Urdu; independent language-specific calibration is required when applicable, while Gujarati calibration is outside the present scope. Script-independent phonological features can complement but not replace script-specific readability.

#### Mātrā Complexity Index (`MCI`)

For descriptive syllable-weight distribution, the **Mātrā Complexity Index**:

$$
\mathrm{MCI}=100\times\frac{\text{heavy syllables}}{\text{all classified syllables}}
$$

measures weight distribution only (not difficulty, sonority, or quality without validation). The denominator counts only _classified_ syllables (excluding _uncertain_ units) and remains undefined when zero syllables are classified rather than dividing by zero or fabricating defaults.

---

#### Conjunct and Virāma Statistics

Report raw virāma counts separately from conjunct-bond and conjunct-cluster counts. Define the script, orthographic segmentation policy, treatment of terminal virāmas, join controls and multi-consonant clusters, and the denominator for each density. A virāma is not automatically an orthographic conjunct. Ratios per word, per akṣara, and per syllable are distinct measures and cannot be substituted for one another within a calibrated formula.

#### Hindi Readability Score (`HRS`)

A Hindi-only `HRS` is a candidate for opt-in readability analysis, separate from `RH1`, `RH2`, `JUK`, and `MCI`. Before implementing it, reconcile the published paper, executable implementation, documentation, coefficient versions, input definitions, conjunct-density denominator, clipping, and evaluation method. The [published record](https://zenodo.org/records/20522230) and [reference implementation](https://github.com/Erprabhat8423/hindi-readability) must not be treated as interchangeable without checking their definitions. In particular, vowel-sign-based “matra complexity” is not automatically the same as the heavy/classified-syllable `MCI` above. Report the formula version, inputs, evidence, and the limits of validation; do not infer Gujarati coefficients from Hindi. Where the definition or necessary evidence remains unresolved, report unavailable or uncertain rather than inventing a score.

---

### 4.2 Latin-Script Readability Baselines & Why Indic Scripts Require Separate Models

Standard English/Latin-script readability formulas illustrate why direct cross-script reuse fails on Brahmic abugidas, where character count, visual unit count, and spoken syllable count diverge sharply from alphabetic Latin assumptions:

#### Flesch–Kincaid Grade Level (`FKGL`)

$$
FKGL = 0.39\left(\frac{\text{Total Words}}{\text{Total Sentences}}\right) + 11.8\left(\frac{\text{Total Syllables}}{\text{Total Words}}\right) - 15.59
$$

Estimates the U.S. school grade level needed to understand the text; lower values indicate easier reading.

#### Flesch Reading Ease (`FRE`)

$$
FRE = 206.835 - 1.015\left(\frac{\text{Total Words}}{\text{Total Sentences}}\right) - 84.6\left(\frac{\text{Total Syllables}}{\text{Total Words}}\right)
$$

Score range: $0\text{–}100$ (scores can fall outside $0\text{–}100$); higher values indicate easier reading.

#### Gunning Fog Index (`GFI`)

$$
GFI = 0.4\left[\left(\frac{\text{Words}}{\text{Sentences}}\right) + 100\left(\frac{\text{Complex Words}}{\text{Words}}\right)\right]
$$

where "complex words" are words with $3$ or more syllables (excluding proper nouns, compounds, and common suffixes). Estimates years of formal education needed.

#### Coleman–Liau Index (`CLI`)

$$
CLI = 0.0588L - 0.296S - 15.8
$$

where $L$ is the average number of letters per $100$ words and $S$ is the average number of sentences per $100$ words.

#### Automated Readability Index (`ARI`)

$$
ARI = 4.71\left(\frac{\text{Characters}}{\text{Words}}\right) + 0.5\left(\frac{\text{Words}}{\text{Sentences}}\right) - 21.43
$$

#### SMOG Index (Simple Measure of Gobbledygook)

$$
SMOG = 1.0430\sqrt{P\times 30/S}+3.1291
$$

where $P$ counts words of at least three syllables and $S$ counts sentences; $3+\sqrt{P}$ is a simplified $30$-sentence procedure (short-text estimates are unstable).

Because `CLI` and `ARI` rely on alphabetic letter/character counts and `FKGL`/`FRE`/`GFI`/`SMOG` assume English syllable norms, applying them directly to Devanagari or Gujarati scalars conflates dependent vowel signs, _virāmas_, and conjuncts with independent alphabetic letters—motivating dedicated Indic models such as `RH1`/`RH2` and `RB1`/`RB2`.

---

### 4.3 Lexical Richness, Diversity, Sophistication & Scaling Laws

Let $N$ be the token count, $V$ the type count, $f_i$ the frequency of type $i$, $V_1$ the number of types occurring once (hapax legomena), and $V_m$ the number of types with frequency $m$ (with $V_2$ denoting dislegomena). Declare tokenization, case, lemmas versus surface forms, language, and punctuation. Empty denominators return _unavailable_; for very short texts, report raw counts and uncertainty rather than applying arbitrary universal cutoffs.

| Metric                           | Formal Definition / Algorithm                                                                                                                                                                                                                                                                                                             | Analytical Scope & Guardrail                                                            |
| -------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| **Ure's Lexical Density**        | Percentage form: $L_d = \frac{\text{Content Words}}{\text{Total Words}} \times 100$ (i.e., $L_d = (\text{Lexical Items} / \text{Total Words}) \times 100$). Proportion form for token set $T = \{t_1, t_2, \dots, t_n\}$ and content-word subset $T_{\text{lex}} \subseteq T$: $L_d = \frac{\lvert T_{\text{lex}}\rvert}{\lvert T\rvert}$ | Higher density reflects more content words under the chosen POS scheme; report coverage |
| **Type–Token Ratio (`TTR`)**     | $\mathrm{TTR}=\frac{\text{unique word types}}{\text{total word tokens}}$; for token sequence $T$ of length $N$ and unique type set $V = \{\text{unique elements of } T\}$, $TTR = \frac{\lvert V\rvert}{N}$ (or $V/N$ when $V$ is the type count)                                                                                         | Sensitive to text length $N$                                                            |
| **`MATTR` (moving-average TTR)** | For window $w$, $\mathrm{MATTR}=\frac{1}{N-w+1}\sum_{j=1}^{N-w+1}\frac{V_j}{w}$, where $V_j$ is the number of types in window $j$. If $N\lt w$, unavailable. Typical windows: $25$, $50$, or $100$ tokens; choose before comparison.                                                                                                      | Local diversity; identical $w$ required                                                 |
| **`MTLD`**                       | Accumulate tokens until $\mathrm{TTR}\leq 0.72$, count a factor and reset. Add partial factor $\frac{1-\mathrm{TTR}}{1-0.72}$ at the end; $\mathrm{MTLD}=N/F$, where $F$ is the factor count including the partial factor. Average forward and backward values. If $F=0$, unavailable.                                                    | Length of lexical diversity segments; unstable on short text (McCarthy & Jarvis 2010)   |
| **`HD-D`**                       | For sample size $d$ (often $42$), $\mathrm{HD}\text{-}\mathrm{D}=\frac{1}{d}\sum_{i=1}^{V}\left[1-\frac{\binom{N-f_i}{d}}{\binom{N}{d}}\right]$. If $N\lt d$, unavailable.                                                                                                                                                                | Expected sample TTR without replacement                                                 |
| **`voc-D`**                      | Repeated subsample TTR at sizes (commonly $35\text{–}50$); fit $\mathrm{TTR}(n)=\frac{D}{n}\left(\sqrt{1+\frac{2n}{D}}-1\right)$ by least squares; record protocol and seed.                                                                                                                                                              | Fitted diversity parameter; no estimator is perfectly length invariant                  |
| **Maas $a^2$**                   | $a^2=\frac{\ln N-\ln V}{(\ln N)^2}$                                                                                                                                                                                                                                                                                                       | Smaller suggests greater diversity; requires $N\gt 1$                                   |
| **Yule $K$**                     | $K=10^4\frac{\sum_{i=1}^{V}f_i^2-N}{N^2}$                                                                                                                                                                                                                                                                                                 | Repetition concentration                                                                |
| **Simpson Concentration**        | $D=\frac{\sum_{i=1}^{V}f_i(f_i-1)}{N(N-1)}$; diversity $=1-D$                                                                                                                                                                                                                                                                             | Probability two distinct tokens drawn without replacement have the same type            |
| **Herdan $C$**                   | $C=\frac{\ln V}{\ln N}$                                                                                                                                                                                                                                                                                                                   | Logarithmic diversity; requires $N\gt 1$                                                |
| **Honoré $R$**                   | $R=\frac{100\ln N}{1-V_1/V}$                                                                                                                                                                                                                                                                                                              | Undefined when every type is hapax ($V_1 = V$)                                          |
| **Hapax / Dislegomena Ratios**   | $V_1/V$ or $V_1/N$ (name denominator); dislegomena $V_2/V$                                                                                                                                                                                                                                                                                | Rare types, not novelty proof                                                           |
| **Zipf / Heaps Scaling Laws**    | Rank-frequency $f(r)\approx Cr^{-s}$; vocabulary growth $V(N)\approx KN^\beta$. Fit log regressions across corpus sizes; check residuals.                                                                                                                                                                                                 | Descriptive scaling, not quality                                                        |
| **Lexical Sophistication**       | Mean log frequency or Zipf-scale frequency of covered tokens; share below reference percentile; mean age-of-acquisition rating                                                                                                                                                                                                            | Use matched language/era reference corpus; report OOV and lexicon coverage              |
| **Diction / Stratum Profile**    | Latinate/Germanic or _tatsama_/_tadbhava_/_deshaj_ fractions among classified types/tokens; formal/colloquial, archaic/modern, abstract/concrete counts                                                                                                                                                                                   | Human or lexicon annotation; keep ambiguous etymology/register in a separate class      |

**Illustrative Lexical Calculations (`rain rain falls softly`):**

- $\mathrm{TTR}=3/4$; Yule $K=1250$.
- `MATTR` with $w=2$: windows `[rain rain]`, `[rain falls]`, and `[falls softly]` have TTR values $0.5$, $1$, and $1$; their average is $5/6$.
- `HD-D` with $d=2$: expected TTR is $11/12$.
- `MTLD`: the forward sequence reaches the $0.72$ threshold after `rain rain`, giving one complete factor, while the remaining two distinct tokens contribute no partial factor, so forward $\mathrm{MTLD}=4$. In reverse, the final TTR is $3/4$, giving partial factor $(1-3/4)/(1-0.72)=25/28$ and reverse $\mathrm{MTLD}=4/(25/28)=4.48$. Their mean is $4.24$ under this convention (illustrative arithmetic only, not a reliable short-text comparison).

---

### 4.4 Information Theory, Dispersion & Sequence Evaluation Mathematics

Information-theoretic, distributional, and sequence-comparison formulas quantify transliteration information loss, orthographic/phonemic predictability, and conversion fidelity:

#### Shannon Information Theory

For token or phoneme probabilities $p_i$ (omitting zero-probability terms), empirical unigram entropy (in bits), conditional entropy, and mutual information are:

$$
H(X)=-\sum_i p_i\log_2 p_i
$$

$$
H(Y\mid X)=-\sum_{x,y}p(x,y)\log_2 p(y\mid x), \qquad I(X;Y)=H(Y)-H(Y\mid X)
$$

Here $H(X \mid Y)$ directly formalizes the residual ambiguity introduced when a lossy conversion maps source sequence $X$ to target sequence $Y$.

#### Pointwise Surprisal & Perplexity (`PPL`)

Under a declared sequence model, tokenizer, and context window:

$$
s_t=-\log_2 P(x_t\mid x_{\lt t}), \qquad \mathrm{PPL}=\exp\left[-\frac{1}{N}\sum_{t=1}^{N}\ln P(x_t\mid\text{context})\right]
$$

Use the same model, tokenizer, and context and report the scoring unit; masked-model pseudo-perplexity differs from autoregressive `PPL`. Non-neural n-gram models are in scope; neural language models are excluded.

#### Jensen–Shannon Divergence

For probability distributions $P$ and $Q$ (e.g., phoneme, character, or syllable-weight distributions):

$$
\mathrm{JSD}(P,Q)=H\left(\frac{P+Q}{2}\right)-\frac{1}{2}H(P)-\frac{1}{2}H(Q)
$$

#### Markov Transition Probability & First-Order Transition Entropy

For symbolic state transitions over observed state set $C$:

$$
P(j\mid i)=\frac{\mathrm{count}(i\to j)}{\mathrm{count}(i\to *)}, \qquad H_{\mathrm{tr}}=-\sum_{a\in C}\hat p(a)\sum_{b\in C}\hat p(b\mid a)\log_2\hat p(b\mid a)
$$

where $\hat p(a)$ is the proportion of adjacent evaluated transitions beginning in class $a$; omit zero-probability terms, declare smoothing for likelihood estimation, and report _unavailable_ if no transition is evaluable. _Illustrative calculation:_ for canonicalized state sequence `ABAB`, both observed transition types are deterministic so $H_{\mathrm{tr}}=0$ bits; for `AABB`, the two transitions from class `A` split between `A` and `B` while the transition from `B` is deterministic, yielding $H_{\mathrm{tr}}=\frac{2}{3}$ bits.

#### Smoothed Distribution & Weighted Mean Vector

For nonnegative class or cue weights $c_r$ across $K$ classes with declared smoothing $\alpha$ (applied only when genuine cue evidence exists), and for weighted feature vectors $\mathbf{v}_i$ over covered tokens in unit $u$:

$$
p_r=\frac{c_r+\alpha}{\sum_{r=1}^{K}c_r+K\alpha}, \qquad \overline{\mathbf{v}}_{u}=\frac{\sum_{i\in u}w_i\mathbf{v}_{i}}{\sum_{i\in u}w_i}
$$

#### Compression Proxy

Compression ratio is only a proxy for description complexity (Kolmogorov complexity is uncomputable in general):

$$
R_c=\frac{\text{compressed bytes}}{\text{raw bytes}}
$$

Long-range self-similarity estimators (such as detrended fluctuation analysis) require sufficiently long sequences and surrogate tests.

#### Unit-Length Dispersion Statistics

For segment, word, _akṣara_, or syllable lengths $l_1, \dots, l_n$ with mean $\bar l$:

$$
\text{population variance}=\frac{\sum_i(l_i-\bar l)^2}{n}, \qquad \mathrm{CV}=\mathrm{SD}/\bar l \quad (\bar l \gt 0)
$$

Report mean, median, population variance, coefficient of variation $\mathrm{CV}$, and entropy over the length-count histogram. _Illustrative calculation:_ whitespace-tokenized segment lengths $(2,5,3,6)$ yield $N=16$, $V=14$, $\mathrm{TTR}=14/16=0.875$, $\bar l=4$, population variance $=2.5$, and $\mathrm{CV}\approx 0.3953$.

#### Character n-gram, Vector & Sequence Evaluation Metrics

**Jaccard Similarity:** For sets of normalized units or n-grams $A$ and $B$:

$$
J(A,B)=\frac{|A\cap B|}{|A\cup B|}
$$

**Distinctness, Repeat Rate & N-gram Novelty:**

$$
\mathrm{Distinct}_n=\frac{\text{unique }n\text{-grams}}{\text{total }n\text{-grams}}, \qquad n\text{-gram repeat rate}=1-\frac{\text{distinct }n\text{-grams}}{\text{total }n\text{-grams}}
$$

$$
n\text{-gram novelty}=\frac{\text{generated }n\text{-grams absent from the declared reference}}{\text{total generated }n\text{-grams}}
$$

**Translation & Transliteration Sequence Metrics:** **`chrF`** (character n-gram precision/recall with $F_\beta$—especially suitable for Indic transliteration and morphologically rich scripts), **`BLEU`** (clipped n-gram precision geometric mean multiplied by brevity penalty; sentence-level BLEU is unstable), **`ROUGE-N`** (overlap recall or $F_1$ variant), **`Self-BLEU`** (mean BLEU of each output against the others), **`BERTScore`** (contextual token similarity precision, recall, and $F_1$), **`MoverScore`** (embedding transport), **`BARTScore`** (conditional log-likelihood), and **`COMET`** (learned multilingual translation quality). Always specify reference, language, and settings. `chrF`, `BLEU`, `ROUGE-N`, and `Self-BLEU` are in scope; `BERTScore`, `MoverScore`, `BARTScore`, and `COMET` are neural reference examples outside the present implementation scope.

**Cosine Similarity, Comparator Distance & Adjacent Cohesion:** For nonzero feature or embedding vectors $\mathbf{a}$ and $\mathbf{b}$ (undefined for zero vectors): neural embeddings are excluded; use declared non-neural feature vectors within the present scope.

$$
\cos(\mathbf{a},\mathbf{b})=\frac{\mathbf{a}\cdot\mathbf{b}}{\lVert\mathbf{a}\rVert\,\lVert\mathbf{b}\rVert}
$$

For a declared, nonempty comparator corpus $C$, raw distance $N$, maximum similarity $S_{\max}$, bounded descriptive novelty $N_b$, and adjacent-segment cohesion $C_{\mathrm{adj}}$ across $m\geq 2$ consecutive segments are:

$$
N=1-\max_{c\in C}\mathrm{sim}(\mathbf{e}_p,\mathbf{e}_c), \qquad S_{\max}=\max_{c\in C}\cos(\mathbf{e}_p,\mathbf{e}_c)
$$

$$
N_b=1-\frac{1+S_{\max}}{2}\in[0,1], \qquad C_{\mathrm{adj}}=\frac{1}{m-1}\sum_{i=1}^{m-1}\cos(\mathbf{e}_i,\mathbf{e}_{i+1})
$$

---

### 4.5 Syntactic Complexity, Corpus Comparison & Structural Combinatorics

When structural analysis extends to sentence-, corpus-, and constraint-level linguistics:

#### Syntactic Complexity Measures

The definitions below are retained for reference. Full dependency and constituency parsing are outside the present scope. Any available shallow heuristic must be identified and evaluated as such; otherwise report the measure unavailable or uncertain.

- Mean and maximum dependency/constituency parse-tree depth.

**Mean Dependency Distance:** Excluding the root,

$$
\frac{\sum\lvert\text{head}-\text{dependent}\rvert}{\text{arcs}}
$$

**Clause Density & Subordination Ratio:**

$$
\text{clause density}=\frac{\text{clauses}}{\text{sentences}}, \qquad \text{subordination ratio}=\frac{\text{subordinate clauses}}{\text{all clauses}}
$$

alongside parataxis/hypotaxis counts, with parse errors and fragments flagged explicitly.

#### Collocation (`PMI`)

Windowed co-occurrence $c(x,y)$ with declared smoothing (noting low counts inflate `PMI`):

$$
\mathrm{PMI}(x,y)=\log_2\frac{p(x,y)}{p(x)p(y)}
$$

#### Corpus Keyness (Log-Likelihood $G^2$)

From $2\times 2$ observed counts $O$ and expected counts $E$ (zero terms contribute $0$):

$$
G^2=2\sum O\ln(O/E)
$$

accompanied by the **log ratio** $\log_2(\text{relative frequencies})$ with smoothing and multiple-testing control.

#### Co-Occurrence Graphs & Standardized Feature Distance

Build co-occurrence graphs over token/lemma nodes with count or `PMI` edge weights for a fixed window (evaluating degree, weighted degree, clustering, and community detection against matched null models). For standardized feature-vector comparison (Burrows' Delta) over $m$ common function-word features standardized on a reference corpus:

$$
\Delta=\frac{1}{m}\sum_{j=1}^{m}|z_{\mathrm{test},j}-z_{\mathrm{author},j}|
$$

evaluated under author/era/genre-controlled held-out splits with open-set rejection (unreliable on very short texts).

#### Constraint Satisfaction & Word-Boundary Combinatorics

For deterministic linguistic or orthographic rule sets (such as permitted word-boundary splits in Sanskrit/Indic _sandhi_ or structural arrangement rules):

$$
\mathrm{CSS}=1-\frac{\text{violations}}{\text{total constraints}}=\frac{\text{passed constraints}}{\text{tested constraints}}
$$

$$
I_c=-\log_2\left(\frac{\text{valid arrangements}}{\text{total arrangements}}\right)=\log_2\left(\frac{\text{total arrangements}}{\text{valid arrangements}}\right), \qquad N_{\mathrm{valid}}=f(B)
$$

where $1.0$ indicates all assessed constraints pass, $I_c$ requires $\text{valid arrangements} \gt 0$ (if none exist, report _infeasible_), and $B$ denotes permitted word-boundary positions. _Illustrative calculation:_ $16$ equiprobable arrangements with $2$ valid give $\log_2(16/2)=3$ bits; $7$ of $8$ verified constraints give $\mathrm{CSS}=0.875$.

#### Held-Out Ranking Metrics

When evaluating ranked retrieval or candidate ordering, report $\mathrm{precision}\text{@}k$ and $\mathrm{NDCG}\text{@}k$ on held-out splits.

---

## Part V — Scientific Measurement, Reliability & Validation Rigor

### 5.1 Four-Way Value Semantics & Missing-Data-Safe Aggregation

Every quantitative or structural output must preserve a strict four-way distinction and **never** substitute $0$ for missing evidence or divide by zero:

1. **Observed Value:** Computed from complete, verified evidence with explicit unit, numerator, denominator, coverage, and profile identity.
2. **Not Applicable (`N/A`):** The structural feature or formula does not apply to the active script, language, or unit type.
3. **Unavailable:** Required lexicon, pronunciation, corpus baseline, or minimum sample window is absent, or the denominator is zero.
4. **Uncertain:** Competing valid dialectal, historical, or orthographic readings disagree and cannot be resolved deterministically from the text alone.

**Missing-Data-Safe Weighted Aggregation:** When aggregating applicable observed scores $s_i$ or transformed feature utilities $f_i(x_i) \in [0, 1]$ over the observed applicable set $A$:

$$
S_{\mathrm{overall}}=\frac{\sum_{i\in A}w_i s_i}{\sum_{i\in A}w_i}, \qquad G_{\mathrm{comp}}=\frac{\sum_{i\in A}w_i f_i(x_i)}{\sum_{i\in A}w_i}
$$

- Normalize features strictly against a fixed reference corpus matched by language, era, length, and tokenization (training min/max or percentiles clipped on held-out data, or $z$-scores with declared transformation); if reference variance is $0$, mark the feature _unavailable_, and never renormalize independently per item.
- An optional target-range mapping $\max\left(0,1-\frac{|x-t|}{d}\right)$ may be used only when $t, d$ are calibrated on independent ratings.
- Report raw features separately by default; withhold overall weighted aggregation whenever applicable observed weight falls below $70$% or a mandatory constraint cannot be evaluated.

---

#### Auditable Measurement Results

Return the raw counts, relevant numerators and denominators, scoring units, tokenization and normalization policies, profile identity, coverage, formula version, and evidence needed to reproduce each quantitative result. A multivariate score must expose its constituent inputs and terms; it need not have a fabricated single numerator or denominator. Preserve observed zero values, explicitly distinguish missing evidence, and retain source data or references needed for verification.

---

### 5.2 Gold-Corpus Construction & Split Discipline

Empirical validation of schwa-deletion rules, syllabification, G2P models, or romanization profiles requires rigorous dataset hygiene:

- **Provenance & Rights Metadata:** Record author, title, historical period, language, script, dialect, source edition, and licensing metadata; never redistribute copyrighted corpora without authorization.
- **Dual Retention & Auditing:** Retain both original and normalized copies; audit OCR/handwriting noise, duplicate editions, and parallel translations.
- **Leakage-Free Held-Out Splitting:** Partition training, validation, and test sets by **document, author, or source**—never by randomly splitting correlated lines or sentences from the same text—and hold out near-duplicates and translations. Select baselines and parameters on validation data only and evaluate the test split once, reporting failure cases, class imbalance, and language/period breakdowns.

---

### 5.3 Inter-Annotator Reliability & Rank Association

Human-annotated benchmarks (for schwa retention, syllabification, _akṣara_/conjunct boundaries, or romanization acceptability) must quantify rater agreement rigorously:

#### Nominal Agreement (Two Raters) — Cohen's $\kappa$

$$
\kappa=\frac{p_o-p_e}{1-p_e}
$$

Use **weighted $\kappa$** for ordinal disagreements and **Fleiss $\kappa$** for multiple raters under appropriate sampling designs. _Illustrative calculation:_ for rater A $[0,1,1,0]$ and rater B $[0,1,0,0]$, observed agreement $p_o=3/4$, expected agreement $p_e=0.5$, and Cohen's $\kappa=0.5$ (toy arithmetic example only).

#### General Agreement with Missing Data & Distance Functions — Krippendorff's $\alpha$

$$
\alpha=1-\frac{D_o}{D_e}
$$

Krippendorff's $\alpha$ accommodates defined distance functions and missing values. If expected disagreement $D_e = 0$, report **undefined** rather than $1$ automatically. Always report raw agreement and confusion matrices alongside chance-corrected statistics.

#### Rank & Continuous Associations

Use **Spearman's $\rho$** (correlation of ranks) and tie-aware **Kendall's $\tau$** (concordance minus discordance) for rank association (recognizing they measure ranking association, not absolute agreement), and appropriate **Intraclass Correlation Coefficients (ICC)** plus **Bland–Altman analysis** (specifying design) for continuous ratings. Keep test–retest and inter-rater **reliability** conceptually distinct from construct, criterion, and content **validity**.

---

### 5.4 Quantitative Validation, Statistical Inference & Round-Trip Diagnostics

#### Task-Specific Accuracy Metrics

Evaluate item-level accuracy (explicitly naming the evaluation grain):

$$
\text{accuracy}=\frac{\text{correct items}}{\text{evaluable labeled items}}
$$

alongside exact pattern match, per-position precision/recall, and **segmentation boundary $F_1$** (where $F_1$ is the harmonic mean of precision and recall); evaluate classifiers via **macro and micro $F_1$**, confusion matrices, and **Brier score / probability calibration** for probabilistic predictions. Compare baseline, model, and human annotators on the identical held-out split.

- **Cluster-Level Inference:** Compute $95$% confidence intervals via **cluster bootstrapping by document or author**—never by bootstrapping correlated tokens independently. For paired system comparisons, apply paired permutation tests or appropriate rank tests, report effect sizes, and control for multiple testing.
- **Round-Trip / Back-Translation Diagnostic Principle:** Round-trip conversion or back-translation is a valuable **diagnostic of divergence and information loss**, not standalone proof of phonological or orthographic correctness (a system can round-trip internally via an erroneous intermediate representation while violating external linguistic standards).

---

#### Reproducible Accuracy & Parity Reporting

Publish reproducible results by conversion direction, scheme, language/profile, option set, implementation version, and runtime. Document fixtures, reference versions, data licenses, exact denominators, normalization, held-out splits, disagreement examples, and uncertainty. Report agreement with other implementations separately from accuracy against independently verified ground truth: shared errors, differing conventions, and intentional pragmatic fallbacks can affect agreement. Verify shared fixture consistency and distinguish cross-runtime parity from proof of linguistic correctness or exact visible-output reversibility.

---

## Part VI — Conceptual Expansion Stages & Linguistic Guarantees

Stages 1–2 apply to the supported scripts. The pan-Indic registry and separate Perso-Arabic companion in Stage 3 are excluded; validation of the supported scripts remains in scope.

| Stage       | Conceptual Capability                                                             | Linguistic & Compatibility Guarantees                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| ----------- | --------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Stage 1** | **Text-Unit Inspection, IPA/Weight Analysis & Reversible Span Alignment**         | - Operates strictly on original/normalized Brahmic input, never on lossy plain-Latin outputs.<br>- Preserves existing conversion outputs unchanged; span alignment is opt-in and satisfies the monotonic partition invariant.<br>- Enforces four-way value semantics (`observed`, `N/A`, `unavailable`, `uncertain`) without zero-division or fabricated defaults.                                                                                                                                                                            |
| **Stage 2** | **Intra-Devanagari & Gujarati Language / Period / Mixed-Script Profiles**         | - Separates Hindi, Sanskrit, Awadhi/Braj, Prakrit/Apabhramsha, Marathi/Konkani, Sindhi, and Gujarati/Kutchi morphological, etymological, and schwa rules.<br>- Supports independent language vs. script span tagging and separate code-switch vs. script-transition tracking.<br>- Keeps existing default Hindi, Gujarati, and Sanskrit conversions stable and restricts calibrated readability norms (`RH1`/`RH2`) strictly to their scope.                                                                                                  |
| **Stage 3 — excluded** | **Pan-Indic Script Registry, Validation Suite & Separate Perso-Arabic Companion** | - Separates Unicode script block from language/period profile and declared transliteration convention (IAST, ISO 15919, ALA-LC, Harvard-Kyoto/ITRANS, Hunterian).<br>- Treats Bengali/Assamese, Odia, Gurmukhi, and Dravidian scripts (including Tamil's `eḻuttu → acai → cīr` hierarchy) via script-specific orthographic and phonological rules.<br>- Isolates unvocalized Perso-Arabic scripts behind a lexicon/G2P boundary and validates all profiles via held-out corpora, inter-annotator agreement, and cluster-bootstrapped metrics. |
