# Audit decisions for ui-ux-pillars (applied)

Each decision below keeps the original wording in the source file, the decision taken, and the reason. Decisions here override the original where they conflict.

## 1. Segmented control vs tabs (kept from the proposal, broader original wording recorded)

- **Original wording, Android translation (material-android.md source, original §45):** "Turn segmented controls into tabs."
- **Original wording, component choice (original §9, §49):** a segmented control selects one mode within one context, with at most five segments on a phone, and is not for actions or navigation.
- **Original wording, tab views (original §15):** "for similar choices use a segmented control."
- **Decision:** segmented controls choose a view or filter (max five segments); tabs are for peer navigation between sections. The Android translation rule applies only when the control switches app sections.
- **Reason:** the original rules conflict. The decision keeps the iOS constraint (mode within one context) and the Android navigation rule (tabs for peer sections).

## 2. Line length (40–60 with an 80 ceiling; Vanilla's 90 rejected)

- **Original wording:** §1 "40–60 characters per line"; §1 table "never above 80" (WCAG 1.4.8); §52 Vanilla "about 90 characters".
- **Decision:** target 40–60; ceiling 80; the 90 figure belongs to the web framework only and is not a mobile rule.
- **Reason:** WCAG 1.4.8 (AAA) names 80; 90 comes from one framework's default.

## 3. Breakpoints (M3 only in the core)

- **Original wording:** M3 600/840/1200/1600 (§1); Fluent 320–479 … 1366–1919 (§46); Microsoft 640/1,008 (§47); Vanilla 620/1036 (§51, §52 of the original). The values 460 and 1681 were added to `vanilla-web.md` from L176 (Vanilla breakpoint settings), not from the original skill.
- **Decision:** the core uses the M3 window classes only. The other systems live in their reference files and are not applied to mobile.
- **Reason:** the Flutter app is measured against Material's window classes; other systems are for reference.

## 4. Cancel placement (not a conflict; scoped by surface)

- **Original wording:** §19 alerts: Cancel on the leading side (L76). The original §49 has no Cancel rule; the Cancel-at-top-right note comes from the Fluent iOS button source (L165), and was never in the original skill.
- **Decision:** the alert rule is kept in `apple-hig.md`. The Fluent iOS note is kept as a source note only and is not applied.

## 5. Fluent and Material FAB

- **Original wording:** §10 medium FAB recommended, small FAB no longer recommended (M3); §48 Fluent FAB labelling and tab-switch behaviour.
- **Decision:** M3 sizing in the core; Fluent labelling kept in `fluent-canonical.md`, marked as reference.

## 6. Motion durations (web values)

- **Original wording:** §51 Vanilla durations 0.1–1 s; §6 and §10 M3 motion.
- **Decision:** web durations stay in `vanilla-web.md` only. The mobile core keeps the M3 motion rules.

## 7. Drawer from expanded width (restored, not a conflict)

- **Original wording (§1, navigation containers):** "From expanded, use the standard drawer or the expanded rail (L34 deprecation note: the drawer is no longer recommended with Material 3 Expressive, and the expanded rail replaces it)."
- **Decision:** the core allows the standard drawer from expanded upward, as the original says. The Expressive note is recorded here as the reason the rail is preferred when Expressive applies.

## 8. Rules restored in this pass

Every item from the comparison's LOST list is now in a reference or the core, with its original section and source tag in brackets. The comparison agent's last run listed 58 lost rules. Restored by file:
- `ui-ux-pillars-proposed.md`: procedure 2 wording, §1 medium/tabs/pane-use/labels, §2 type scale, §9 alert and dialog notes.
- `apple-hig.md`: 37 rules (§10–§35).
- `material-android.md`: 3 rules (§36, §39, §42).
- `fluent-canonical.md`: 5 rules (§38, §46, §49).
- `vanilla-web.md`: 1 rule (§50).

## 9. Provenance map (original section to proposal location)

| Original | Proposal location | Source tags kept |
|---|---|---|
| Procedure | core, Procedure | none |
| §1 layout, navigation, widths | core §1 | M3 (read), L31, L33, L34, L35, L37–L40 |
| §2 tokens | core §2 | none |
| §3 accessibility | core §3 | WCAG 2.5.8, 2.4.11, 2.5.7 |
| §4–§8 states, shared API, motion, Nielsen, performance | core §4–§8 | Nielsen 1, 4, 9; Nielsen 1993 |
| §9 component choice | core §9 | M3, L41–L44 |
| §10 foundations | apple-hig.md, material-android.md | L45–L49, M3, L47 |
| §11–§35 HIG patterns | apple-hig.md | L50–L110 |
| §36–§45 Android | material-android.md | L118–L145 |
| §46–§49 Fluent, Canonical, Microsoft | fluent-canonical.md | L146–L173 |
| §50–§52 Vanilla | vanilla-web.md | L174–L190 |

**Known gap:** the core's §9 table and §1 rules lost their per-row tags when condensed. Closed: the tags were restored in §9–§10.

## 10. Known condensations accepted for the split (fifth audit pass)

Each item keeps its original wording, source tag and the reason it is condensed. The split keeps the core short; the exact text is recoverable from the original `SKILL.md`.

| # | Original section | Original wording (short) | Source tag | Proposal wording | Rationale for condensation |
|---|---|---|---|---|---|
| 1 | Procedure 2 | "Ask them questions instead of handing them a document to fill." | none | not in proposal | Procedure wording in core is shorter; the intent (ask, do not hand a form) is accepted as a known loss |
| 2 | §20 Adaptation | "Resize for window sizes and orientation changes (HIG, L81)." | HIG L81 | §21 keeps "check every combination" only | Covered by §21 size-class rule; L81 kept as a source note only |
| 3 | §1 pane table, Expanded | "List-detail: list (or navigation) on the left, detail on the right; a supporting pane can collapse." | M3 | "List-detail; a supporting pane can collapse" | Restored in SKILL.md §1 (provenance block, "Final restorations") |
| 4 | §1 pane table, Large | "One or two panes: list-detail, with a supporting pane only when it can collapse." | M3 | "List-detail, with a supporting pane only when it can collapse" | Restored in SKILL.md §1 (provenance block, "Final restorations") |
| 5 | §1 pane table, Extra-large | "Up to three panes: navigation, main content, supporting content (for example, a conversation list next to a chat)." | M3 | "Up to three panes; the third collapses" | Restored in SKILL.md §1 (provenance block, "Final restorations") |
| 6 | §1 pane table, Use column | "Phone, narrow window; tablet portrait, half-screen window; desktop window; ultra-wide monitor." | none | "phone, tablet, desktop, ultra-wide monitor" (provenance block) | Mapping of use to class is lost; restore from the original table if needed |
| 7 | §1 route versus pane | "The same action opens a route on compact and a pane on expanded." | none | omitted | Consequence of the route-versus-pane rule; the rule itself is kept |
| 8 | §1 width table, Lists | "840 (the M3 expanded breakpoint, reused as a width)." | M3 expanded breakpoint | "840, choice" | Rationale (reuses M3 breakpoint) is lost; the value is kept |
| 9 | §21 size classes | "Check every combination, including resized windows." | HIG L82 | "check every combination" | "Resized windows" dropped; resized windows are covered by the §1 breakpoint tests |
| 10 | §49 card nudge | "A dismissible reminder or recommendation at the top of a screen." (no placement beyond "top") | Fluent iOS L172 | "beneath the navigation bar" added | The added placement comes from the Fluent source (L172), not the original; kept as source note |
| 11 | §48 progress | "Add an animated label for screen readers." | Fluent Android L158 | "short screen-reader label without a full stop" | "Animated" dropped; the label rule is kept |
| 12 | §1 five questions | "Five questions when moving across breakpoints (Material 3)." | M3 | rule line without "(Material 3)" tag | Original tag (Material 3) recorded here; the rule stays in SKILL.md §1. The earlier "§9 note" never existed |

**Decision:** these 12 items are accepted as known condensations. The split keeps the core short. The original wording stays in the original `SKILL.md` and is recoverable there.

## 11. Changes in the fix pass (current branch)

- **Segmented control vs tabs (kept deliberately):** the Android translation rule in `material-android.md` is narrowed on purpose (decision 1). The original wording, "Turn segmented controls into tabs.", is kept in this file for provenance and as the source reference. Rationale is in decision 1 and was not changed by this pass.
- **Layout decision (restored):** the original prohibition on deciding by device type is back in SKILL.md §1: decide by the width the widget gets, never orientation or device type.
- **Spinner (restored, not superseded):** the original rule "A spinner is for background work or small areas, and is not labelled" is back in `apple-hig.md` §22. Nothing supersedes it.
- **Audit log corrections:** items 3, 4 and 5 of section 10 now point to the restored pane text in SKILL.md §1. Item 12 now states that the tag is recorded here and that the earlier "§9 note" never existed.

## 12. Scope and overlap changes (this branch, from the cross-check against the original baseline)

- **Notification copy (item 1):** scope tags added. Vanilla limits (L175) apply to web UI notifications; Android limits (L127) apply to system notifications. They do not transfer.
- **Button positions (item 2):** scope tags added. Alert placement (HIG L75) applies to alerts; navigation-bar placement (Fluent L165) applies to the bar.
- **Trigger overlap (item 3):** the description now limits the skill to reviewing existing UI. New UI goes through `frontend-design` and `flutter-design-system` first.
- **Distinctiveness (item 4):** brand distinctiveness coexists with Material defaults through the seed, a curated type family in `textTheme`, and a `ThemeExtension`. Source: frontend-design plugin, design principles.
- **Typography checks (item 5):** three review checks added (single accent word, all-caps labels, decorative labels). Source: frontend-design plugin, typography.
- **Action naming (item 6):** action labels state what happens and keep one name through the flow. Source: frontend-design plugin, writing guidance; pt-BR uses `ux-copy-ptbr`.
- **Figma (item 7):** NOT VERIFIED. No Figma variable or token rule is recorded, because the Figma skills are not readable on disk.
- **Process routing (item 8):** new UI goes through `frontend-design` and `flutter-design-system` first; this skill reviews the result.

## 13. Fix pass after the branch audit

- **Section numbers:** a `§N` marked "original" refers to the single baseline file at `08a85e5`. Current locations are in §9 below and in `PATTERNS.md` citations, which now name the file and the original section.
- **Tabs vs segmented (status reconciled):** segmented controls choose a view within one screen (max 5 segments); tabs group content at one level; the bar and drawer navigate peer sections. The Android translation rule stays narrowed (decision 1).
- **80-character ceiling and Expressive drawer note:** restored in SKILL.md §1 only (running-text line under the width table).
- **Scope tags:** the Fluent navigation-bar rule is no longer tagged iOS HIG; passkeys and text-size rules carry Android tags.
- **Status (after §17):** the "brief wins" clause from frontend-design is now in SKILL.md §2. The L41–L49 specific rules are marked NOT VERIFIED (literature read only in part). `evals/ui-ux-pillars.json` is not run: the owner decided on 2026-11-30 not to run the evals for cost reasons, so a run needs the owner's approval. The duplicates and the snackbar conflict were resolved in §14 and §16.

## 14. Duplicate merge in apple-hig.md (this pass)

Each merged bullet keeps the original section and tag. Trimmed or moved lines:
- Clear button: the duplicate "- Text fields: a clear button for quick clearing (L84)." was removed; the rule now sits in the §22 text-fields bullet, tagged L84, as "a clear button for quick clearing (L84)".
- Pickers: three bullets (§22, L85) merged into one bullet "[§22, L85]". The removed lines were "compact for tight space" (§22 original), "use a picker for medium-to-long lists" (L85) and "a graphical or inline picker for ranges" (L85).
- Full screen: "hide toolbars only if a familiar gesture restores them (L62)" moved into the §15 full-screen bullet (L62); the duplicate bullet removed.
- Haptics: "the best haptic is one people notice only when it is off (L55)" and "long-running haptics dilute the feedback [§13, L55]" moved into the §13 haptics bullet (L55); the two duplicate bullets removed.
- No rule was dropped; each sentence is in exactly one place.

## 15. PATTERNS P44–P50 re-pointed (this pass)

- P44–P50 cited "SKILL.md §10 (original §10)", but the foundations text is not in §10 (the platform summary). Each row now names where its rule sits.
- P45 (type: platform default and minimum sizes; thin weights need a larger size) was already present in the split: iOS type in references/apple-hig.md, thin-weight line in apple-hig.md §16, legibility check in SKILL.md §10. Only the row pointer was wrong; it is fixed.

## 16. Decisions closing the open gates

- **Snackbar (Option B, decided by the user):** on compact (< 600 dp) the snackbar stays full width; from medium (600 dp+) it is sized to its text with `floating` and a maximum width of 480 dp (480 is a project choice). The width table, the note and the line on snackbars from medium now say the same. The earlier conflict was "from 600 dp, floating, width 480" against "from medium"; the M3 snackbar page was read and gives no 480 number, so 480 stays a choice.
- **Literature additions (decided):** the desktop breakpoints and title-bar rules in `fluent-canonical.md` and the Vanilla rules in `vanilla-web.md` are kept as post-baseline reference additions. They are not applied to the mobile core, and each file says so.
- **frontend-design citations (decided):** kept, each marked `NOT VERIFIED: plugin not on disk`, until the plugin is available locally to check against.

## 17. Closing the last open items

- **"Brief wins" (frontend-design, typography):** added to SKILL.md §2 in both copies. Where the brief fixes a visual direction, the brief is followed; the typography checks apply where it leaves the choice open.
- **L41–L49 literature:** the rows were read only in part (first 2,500 characters). Each row now says the specific rules cited from it are NOT VERIFIED until re-read in full. No rule was removed.
- **Evals:** `evals/ui-ux-pillars.json` is not run, per the owner's 2026-11-30 decision recorded in `evals/README.md`. A run needs approval.

## 18. Promotions and integrations (branch skills/promocao-ui-ux)

- **Group A (core §3, §6):** A1 keyboard-only focus ring, A2 Alt+digit shortcuts, A3 HeroController per navigator, A4 Semantics state flags, A5 custom tap targets. Device, pinned-version and reserved-key items stay NOT VERIFIED. Keyboard insets have no source in any repository and stay NOT VERIFIED.
- **Group B (integrations):** a11y-audit (state flags, test recipes, shortcut checks), flutter-design-system (state flags and InkWell rule, one-screen theme override, pair and drawer tests), flutter-go-router-navigation (Hero per Navigator, StatefulShellRoute branches, root navigator), ui-handoff-spec (element row format with a keyboard column), ux-copy-ptbr (one term per concept).
- **Group C (new skills):** flutter-keyboard-shortcuts and shared-skill-sync. The Hero and motion routing rules are folded into flutter-go-router-navigation, not a standalone skill; flutter-adaptive-panes stays in flutter-design-system Rule 3.
- **Project override (open item, decided):** the core keeps the app bar uncapped by default. A project's SPECIFICS.md may override that default for its own app. No project SPECIFICS file is edited in this pass; target repositories change only after review.
- **Literature and patterns:** L191–L193 added (L191 and L192 without URL until a source is found); P230–P234 added for A1–A5.

## 19. Changes from the dry run on bible_with_me and the SDK (2026-12-01)

Each change answers one failure found by applying the skill to real files. The app-side failures themselves belong to their repositories and are not fixed here.

- **§3 Text scale 200% (titles):** the dry run could not tell whether an app-bar title counts as truncated text. Reason: the rule now allows an ellipsis only when the full text appears elsewhere on the same screen; the 200% result stays NOT VERIFIED.
- **§3 Shortcuts (Ctrl+letter and bare keys):** the rule covered digits only, so Ctrl+F on Web (bible_with_me) went unflagged. Reason: Ctrl+letter collisions and bare-key capture of text input are now named. Source is the dry run, not a published standard; NOT VERIFIED.
- **§4 Busy controls keep their name:** the submit button lost its accessible name while a spinner replaced its label (bible_with_me). Reason: a busy control keeps its name; NOT VERIFIED until read on a device.
- **§4 Disabled icon-only controls:** a disabled chevron had no reason shown (SDK). The rule for "say why it is disabled" was written for forms and did not fit icon controls. Reason: the reason may be a tooltip or nearby text, or the list edge if that makes it obvious; NOT VERIFIED.
- **§5 Localization in published packages:** the rule did not say whether a published package may ship its own strings (the SDK does). Reason: allowed only when the caller can override them; a fixed language is a finding.
- **§7 #6 Affordance of text buttons:** a text button used as a control had no affordance (SDK example). Reason: a visible affordance is required; NOT VERIFIED.

Not changed: the Procedure step about asking questions when a user is available. The dry run was non-interactive, so that step was not tested and is not a gap in the rule.
