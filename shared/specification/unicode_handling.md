# Unicode Handling Specification

This document details the Unicode representation rules, normalization forms (NFD/NFC), combining mark sorting, and tag-based metadata encoding utilized by the Indic Script Converter.

---

## 1. NFD & Combining Marks

In Latin-script transliterations, complex characters are often represented as a base letter followed by one or more combining marks (diacritics).

- **Canonical Representation**: base letter + diacritics.
- **Decomposed Form (NFD)**: Re-orders combining characters into a canonical sequence based on their Unicode combining class. For example:
  - `ṛ́` is decomposed into Base `r` (U+0072) + Combining Dot Below `◌̣` (U+0323) + Combining Acute `◌́` (U+0301).
- **Combined Form (NFC)**: Merges base letters and combining marks into single precomposed characters where available (e.g. `ṛ` U+1E5B).

### normalisationForm Options
The transliteration engine supports three normalization policies:
1. `preserve`: Keeps the input string's normalization exactly as-is.
2. `nfc`: Normalizes all outputs to Unicode NFC.
3. `nfd`: Normalizes all outputs to Unicode NFD.

---

## 2. Exact Round-Trip Metadata Encoding (Unicode Tag Trailer)

To guarantee true exact round-trip reverse conversion (e.g. restoring original casing, custom punctuation, or lossy character mappings), the transliteration engine embeds metadata directly into the output string using **invisible Unicode Tag characters**.

### The tag block
Unicode defines Tag characters in the range `U+E0000` to `U+E007F`, which are designed to be completely invisible and ignored by layout engines.

### Encoding Protocol
1. The exact original source string is encoded as raw UTF-16LE bytes (preserving any unpaired surrogates identically across runtimes).
2. The UTF-16LE source bytes are encoded as unpadded base64url (`EncodedSource`).
3. Two 8-character lowercase hexadecimal FNV-1a-32 checksums are computed: one over the UTF-16LE source bytes (`SourceHash`) and one over the UTF-16LE bytes of the rendered output string (`RenderedHash`).
4. The ASCII payload `LIT1:<EncodedSource>:<SourceHash>:<RenderedHash>` is wrapped between `U+E0001` (`LANGUAGE TAG`) and `U+E007F` (`CANCEL TAG`), with each ASCII byte `b` (`0x20..0x7E`) shifted to `U+E0000 + b`.
5. The resulting tag string is appended as an invisible trailer to the rendered text (with JSON envelope serialization using schema `'indic-script-converter/1'`).

During reverse conversion, the engine extracts this trailer, shifts the tags back to ASCII bytes, validates both FNV-1a-32 checksums (rejecting any visibly tampered output), and reconstructs the exact original source string. Direct Devanagari ↔ Gujarati conversions reuse this same `LIT1:` tag envelope with typed source prefixes (`ISC:D:` for Devanagari sources and `ISC:G:` for Gujarati sources) so direct script recovery never collides with IAST-source recovery.

Variation selectors (`U+FE00..U+FE0F`, `U+E0100..U+E01EF`) and joiners/grapheme joiner (`U+200C` ZWNJ, `U+200D` ZWJ, `U+034F` CGJ) are recognized by the Brahmic parser as zero-phonetic format controls that never create or delete inherent vowels.
