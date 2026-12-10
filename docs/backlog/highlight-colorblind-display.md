# Highlight colours: colour-blind palette converted on display (registered 2026-12-09)

> Status: ✅ implemented on branch `feat/highlight-colorblind-display` (R1-R4, tests green; not released) | Owner decision 2026-12-09
> (pt-BR): "eu recomendaria convert on display para manter coerente - e manter
> para daltônico true por padrão". Order: this item → tag → `bible_with_me`
> (§ "Cores de destaque: paleta para daltonismo convertida na exibição" in its
> `docs/BACKLOG.md`). Additive API with defaults that keep the display; one behaviour change for
> hosts passing `colors:` (`onColorSelected` now reports the canonical hex).

**Facts (checked 2026-12-09):**
- The Highlights API accepts any `color` matching `^[0-9a-f]{6}$` (official
  docs example `44aa44`); the Notes API `color` is the same 6-digit lowercase hex.
- `HighlightColors.all` (yellow `fffe00`, green `5dff79`, cyan `00d6ff`, orange
  `ffc66f`, pink `ff95ef`) and `HighlightColors.colorblindSafe` (`f2e98a`,
  `80cbb3`, `8ecdf2`, `e6b366`, `dda6c2`) are client-side constants, same index
  order (`core/lib/src/highlights/models/highlight.dart:50-83`). Its doc comment
  says a highlight "already stores its own hex, this only changes what's
  OFFERED", which is the behaviour this item replaces.
- `VerseActionSheet` (`ui/lib/src/widgets/verse_action_sheet.dart:11-19`) names
  only the 5 standard hexes for screen readers; a safe-palette swatch is read
  as its raw hex ("f2e98a"). Accessibility defect, fixed here (R3.2).
- `BibleTextView.verseHighlights` paints whatever hex it receives.

**Decision:** the account always stores the **canonical** (standard) hex, the
one other YouVersion apps show. The colour-blind palette is a **display**
choice of the host app: with it on, every place that paints a highlight colour
paints the index-matched safe colour.

## Spec

Out of scope: a nearest-colour rule for hexes outside both palettes (rendered
as is, see R1.3); storing the preference (host app's job); changing the
standard palette.

**R1 Mapping helpers in `youversion_platform_core`.** `HighlightColors` SHALL
gain `displayColor(String hex, {required bool colorblind})` and
`canonicalColor(String hex)`, both accepting upper/lower case and an optional
leading `#`, both returning 6-digit lowercase hex.
- R1.1 WHEN `displayColor('fffe00', colorblind: true)` THEN `f2e98a`; for each
  of the 5 indexes the standard maps to the safe colour at the same index.
- R1.2 WHEN `displayColor('f2e98a', colorblind: false)` THEN `fffe00` (a safe hex
  stored earlier by an app is shown as standard when the palette is off);
  `displayColor('f2e98a', colorblind: true)` THEN `f2e98a`.
- R1.3 WHEN the hex is in neither palette (e.g. `44aa44` from another app or a
  note) THEN both helpers return it unchanged (normalized).
- R1.4 WHEN `canonicalColor('80CBB3')` THEN `5dff79`; `canonicalColor('#FFFE00')`
  THEN `fffe00`; outside both palettes unchanged.
- R1.5 Round trip: for every hex `h` in either palette,
  `canonicalColor(displayColor(h, colorblind: x)) == canonicalColor(h)` for
  both values of `x`.
- R1.6 WHEN the input is not a 6-digit hex THEN `ArgumentError` (same rule as
  the API's pattern).

**R2 Writes store the canonical hex.** `YouVersionHighlightsClient.
createHighlight`/`updateHighlight` and `YouVersionHighlightsSyncEngine` keep
sending what the caller passes (no hidden rewrite in the client); the
`_reader`/`_ui` widgets SHALL pass `canonicalColor(selected)` when the user picks
a swatch.
- R2.1 WHEN a user with the palette on taps the safe green swatch THEN the
  request body has `"color": "5dff79"`.

**R3 `_ui` takes a `colorblind` flag.** `VerseActionSheet` and `BibleTextView`
(and `BibleReader` in `_reader`, passing it through) SHALL accept
`bool colorblindPalette = false` (default keeps today's behaviour for other
apps; `colors` is drawn as given when the flag is off).
- R3.1 WHEN `colorblindPalette: true` THEN the sheet offers the 5 safe swatches,
  `BibleTextView` paints `displayColor(stored, colorblind: true)` for each
  verse, and the selected-swatch ring compares `canonicalColor` values (a verse
  stored as `fffe00` shows the safe yellow swatch as selected).
- R3.2 Swatch semantics SHALL use the colour **name by index** for both
  palettes ("Amarelo", "Verde"…, existing `highlightColor*` strings), never the
  raw hex.
- R3.3 WHEN `colorblindPalette: false` and a verse is stored with a safe hex
  THEN it is painted with the standard colour of the same index (R1.2).

**R4 Docs.** The `HighlightColors` doc comment SHALL state the new rule
(store canonical, convert on display); `CHANGELOG.md` (core, ui, reader) lists
the additions and the `onColorSelected` canonical-hex behaviour change.

Tests: unit tests for R1.1-R1.6 (table over all 10 palette hexes + 2 outside
hexes + invalid input); widget tests with fakes for R2.1, R3.1, R3.2, R3.3
(`BibleTextView` span colours, `VerseActionSheet` semantics labels). No live call.
