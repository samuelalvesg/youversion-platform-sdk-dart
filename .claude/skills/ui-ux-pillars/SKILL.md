---
name: ui-ux-pillars
description: UI/UX review checklist for Flutter shared components and screens, grounded in Material 3 adaptive guidance, WCAG 2.2, Nielsen's 10 usability heuristics and mobile-first performance. Use when reviewing an existing Flutter screen or shared component, its states, navigation shell, tokens or copy against these references. For new UI, route through `frontend-design` (verified against the local plugin copy) (visual direction) and `flutter-design-system` (code) first.
---

> Before acting, read `SPECIFICS.md` in this skill's folder if it exists. Start your answer with one line: `SPECIFICS: read` or `SPECIFICS: absent`.

# UI/UX pillars (core)

Check each section and cite file:line. Claim a contrast, layout or timing result only after measuring it. Anything judged only by reading code is `NOT VERIFIED`.

Platform detail lives in references, loaded when that platform is in scope:
- `references/apple-hig.md`: iOS and macOS rules (HIG).
- `references/material-android.md`: Android rules (Material guidelines).
- `references/fluent-canonical.md`: Fluent 2 and Canonical. Desktop and reference only.
- `references/vanilla-web.md`: web framework rules. Web only.

## Procedure

This skill reviews existing UI. Create new UI through `frontend-design` (verified against the local plugin copy) (visual direction) and `flutter-design-system` (code) first, then review the result here.

1. **Scope:** the screen or shared component, and its states (default, loading, empty, error).
2. **Reference list:** when a user is available, ask one question per flow before showing findings. Offer "No problem" and "Not used recently". Ask width and severity (1 annoys, 2 slows, 3 blocks) per reported problem.
3. **Run sections 1 to 8** on that scope. Skip a section only with a written reason.
4. **Record each finding** with file:line, the reference (section, WCAG number or heuristic number) and priority (high, medium, low).
5. **Mark the rest** `NOT VERIFIED` (for example, screen-reader behaviour, device timing).

## 1. Layout and navigation (Material 3 first)

**Window classes** (by the width the widget gets, via `LayoutBuilder`, never orientation or device type):

| Class | Width (dp) | Layout |
|---|---|---|
| Compact | < 600 | One pane; bottom bar or modal drawer; detail opens as a route |
| Medium | 600–839 | Navigation rail and one pane; two panes only for low-density content with clear actions; dense content stays in one pane |
| Expanded | 840–1199 | List-detail; a supporting pane can collapse |
| Large | 1200–1599 | List-detail, with a supporting pane only when it can collapse |
| Extra-large | ≥ 1600 | Up to three panes; the third collapses |

- Design the phone layout first. Wider layouts add space and panes; what a screen does stays the same. Every screen is complete and usable in one column at the compact width.
- Route versus pane: the route decides the main pane; side panes are state, so one function decides, and callers have no width checks.
- Keep state across width changes: show or hide parts of one widget tree. Do not swap `if (wide) Row else Column`, which remounts and loses scroll, focus and typed text.
- Test breakpoints at 599, 600, 1199, 1200, 1599 and 1600 dp, on real windows.
- Pane widths have a minimum and a maximum. Record the list width and the minimum detail width as project choices; do not present them as Material numbers.

**Navigation counts:**
- Bar: 3 to 5 destinations, mobile and tablet only. Labels 1 to 2 words, never truncated. Fixed positions.
- Fewer than 3 peer destinations: tabs group the content at one level, not navigation. More than 5: rail or drawer.
- Rail: 3 to 7 items, never fully hidden. Compact always uses a bar.

**Navigation containers:**

| Pattern | Use when | Do not use when |
|---|---|---|
| Modal drawer | Compact or medium, as the only navigation for 5+ destinations or 2+ levels; from expanded upward, the standard drawer or the expanded rail (L34: the drawer is no longer recommended with Material 3 Expressive, and the expanded rail replaces it) | Fewer than 5 destinations; beside a bar or rail |
| Collapsible sidebar (rail or extended) | Expanded and large; the user toggles it | Compact |
| Resizable splitter | A desktop screen where the user sets a ratio | Default for app screens and phones |

- Drawer: scrim behind it; closes on a destination, scrim tap, Back or Escape; opens from a labelled control; focus moves in and returns to the trigger; never covers the focused element.
- Sidebar: collapsed keeps every destination as an icon with a tooltip and accessible name; the toggle is a labelled, keyboard-reachable button.
- Splitter (only if the user drags): focusable separator; arrows move it; Home and End go to its limits; both panes keep minimum widths; a single-pointer alternative exists (WCAG 2.5.7).

**Maximum widths** (dp):

| Element | Maximum | Level |
|---|---|---|
| Single-column form | 480 | choice |
| Lists, settings, cards page | 840 | choice |
| Basic dialog | 280–560 | M3 read |
| Full-screen dialog | Compact only | M3 read |
| Bottom sheet | 640 | M3 read |
| Side sheet | 400 | M3 read |
| Search bar | 360–720 | M3 read |
| Menu | 112–280 | framework source |
| Snackbar | Compact (< 600 dp): full width. From medium (600 dp+): sized to its text, `floating`, maximum width 480 | M3 snackbar/guidelines, read; 480 choice |

- The framework default for a snackbar is full width. On compact (< 600 dp) keep it full width; from medium (600 dp+) use `floating` with a maximum width of 480 (480 is a choice).
- Compact uses the full width with margins. Above 600 dp, content and components get a maximum and do not stretch.
- Running text: 40–60 characters per line; never above 80 (WCAG 1.4.8, AAA).
- Set limits once in the theme, not per call. Centre in scroll views with padding so the empty sides still scroll.

**Tabs and app bars:** tabs group related content at one level; navigation covers distinct pages. An app bar carries one primary action, two at most; more go into a toolbar.

## 2. Tokens and theme

- Light and dark come from one path (`ColorScheme.fromSeed(brightness:)`). No hard-coded `Colors.*` in text styles or widgets.
- Use colour pairs: `errorContainer` with `onErrorContainer`, `primary` with `onPrimary`. Status colours beyond the scheme go in a `ThemeExtension` with `on*` pairs.
- Type scale from `textTheme`. A font downloaded at runtime is a recorded decision (offline, privacy).
- Spacing from a 4/8 scale constant, not literals.
- Consistency (Nielsen 4): the same control, label and token for the same job on every screen.
- Typography review checks [frontend-design (verified against the local plugin copy), typography anti-patterns]: no single accent word in a headline; no all-caps labels; no decorative label above content unless the content is a real sequence. Where the brief fixes a visual direction, follow the brief; these checks apply where the brief leaves the choice open.
- Figma alignment: `NOT VERIFIED`. The Figma skills are not readable on disk; no Figma variable or token rule is recorded yet.

## 3. Accessibility

- **Touch targets:** 48 dp Android (L118), 44 pt iOS (HIG L89). Prefer `InkWell` or `IconButton` for custom tap targets; a `GestureDetector` target must reach that minimum (L118, L89) and carry a name. WCAG 2.2 AA floor is 24 px (2.5.8). Games may use 28 pt (HIG L89; platform exception).
- **Contrast:** text 4.5:1; large text and non-text (icons, borders that carry meaning) 3:1. Optional HIG 7:1 for small custom text.
- **Meaning:** never by colour alone. Pair colour with text or an icon.
- **Focus:** visible against both themes. Show the focus ring only in keyboard (traditional) highlight mode; pointer focus shows no ring (`FocusManager.instance.highlightMode`; source: internal app code, not a published standard). Device behaviour NOT VERIFIED. Overlays must not hide the focused element (WCAG 2.4.11, AA): partial overlap passes, full coverage fails. Test through the overlay with keyboard focus.
- **Keyboard:** Tab follows reading order; arrows move between siblings; Enter and Space activate. On web and desktop, prefer Alt+digit over Ctrl+digit, because Ctrl+digit is commonly used by browsers for tab switching (NOT VERIFIED per platform; L191). Shortcuts must not collide with browser or OS keys (source: internal app code). Ctrl+letter shortcuts (for example Ctrl+F, Ctrl+T, Ctrl+W) collide with browser shortcuts on Web: prefer Alt. A bare key (Enter, Escape) must not take input from a focused text field (NOT VERIFIED until tested; project rule). Test with `sendKeyEvent`.
- **Text scale 200%:** text wraps. A title may truncate with an ellipsis only when its full text is shown elsewhere on the same screen; the 200% result is NOT VERIFIED until tested (project rule).
- **Motion:** respect reduced motion (`MediaQuery.disableAnimationsOf(context)`). Motion becomes a cut.
- **Screen readers:** every control has a label and, where it applies, its state (`button`, `selected`, `expanded`) (WCAG 4.1.2; L193, NOT VERIFIED); decorative items are excluded; errors are announced (`liveRegion`). NOT VERIFIED until tested with TalkBack or VoiceOver.

## 4. States, feedback and timing

- Every component lists default, hover, focus, pressed, disabled, loading, empty and error.
- Empty: one clear next step. Hover: no hover on touch screens (no source in docs/LITERATURE.md; hover values on pointer devices NOT VERIFIED). Pressed: platform feedback (see references/material-android.md and references/apple-hig.md); exact values NOT VERIFIED. Disabled: the dimmed control's contrast is NOT VERIFIED until measured; say why it is disabled (heuristic 5).
- Every action that takes time shows feedback.
- A control that shows a spinner while busy keeps its accessible name (its visible label or a `semanticsLabel`); a spinner that replaces the whole label has no name. NOT VERIFIED until read on TalkBack or VoiceOver (project rule).
- A disabled icon-only control gets a tooltip or nearby text that says why, unless the edge of a list makes the reason obvious (for example, the first or last chapter). NOT VERIFIED until tested (project rule).
- **Timing (Nielsen 1, 1993):** under about 1 s, an indicator is optional; from about 1 s, show progress; from about 10 s, show progress with an estimate or cancel. Mark `NOT VERIFIED` until measured.
- **Progress:** determinate when the duration is known, indeterminate when not. Indicators are transient (HIG, L48). Do not switch the indicator type for the same activity.
- **Loading:** placeholders in the shape of the coming content over a lone spinner. Keep existing data on screen while refreshing. Static under reduced motion.
- **Errors (Nielsen 9):** next to the source; colour plus text or icon; say what happened and how to recover; no blame; announced; with an action when one exists.
- **Field validation:** check per character, on blur or on Return; placeholder text is never required information (Fluent iOS L164).
- **Feedback:** match delivery to significance: status is passive; a data-loss risk interrupts. Confirm significant completions only.

## 5. Shared package API

- Labels, tooltips and messages come from parameters, not fixed language. A package used by one app may default them to that app's language; a published package takes them from the caller. A published package may ship its own strings only when the caller can override them (parameter or locale delegate); a fixed language is a finding (project rule).
- Changed defaults are breaking: CHANGELOG and version.
- Each finding ships with a widget test: semantics, text scale, dark theme, narrow and wide width.

## 6. Motion

- Pick the pattern by relationship: container transform (card to detail), shared axis (spatial or flow), fade through (unrelated destinations), fade (dialogs, menus).
- `Hero` needs a route push. A tab switch is not a route. Behaviour inside `OpenContainer` or `PageTransitionSwitcher` is `NOT VERIFIED` until tested on the project's Flutter version.
- `HeroController` is per navigator: check it for nested or shell routes. NOT VERIFIED on the pinned Flutter version (source: internal app code).
- Durations and curves come from one token set. Animate `transform` and `opacity`.
- Check `animations` package compatibility with the UI library before proposing it.

## 7. Usability: Nielsen's heuristics

Heuristics 2 (match with the real world) is in `ux-copy-ptbr`; 4 in section 2; 9 in section 4.

| # | Check | Pass when |
|---|---|---|
| 1 | Status | Section 4 timing met, or `NOT VERIFIED` |
| 3 | User control and freedom | Every destructive or multi-step action has Cancel, Back or Undo |
| 5 | Error prevention | Invalid input constrained before submit; destructive actions confirm; a disabled control says why |
| 6 | Recognition over recall | Options and context visible on the screen; a text button used as a control has a visible affordance (chevron or underline) (project rule; NOT VERIFIED) |
| 7 | Flexibility and efficiency | Shortcuts exist without hiding the basic path; documented and switchable |
| 8 | Minimalist design | Only what the task needs; no decoration competes with the primary action |
| 10 | Help | Reachable from the screen, searchable, concrete steps |

Walk each main task and count its steps. Creating something and then editing it to fill what the first form left out is a finding (heuristic 7).

## 8. Context and performance

- Design and test for the smallest screen and a low-end device first.
- Set a budget and record it in the item. For Flutter Web: LCP ≤ 2.5 s, INP ≤ 200 ms, CLS ≤ 0.1 [unsourced: not in docs/LITERATURE.md; NOT VERIFIED until sourced and measured].
- Flows used on the move finish in few taps; defer optional content; keep images and fonts small.
- Measurement belongs to `performance-profiling`. This skill checks that the budget exists.

## 9. Component choice

Choose by the priority of the message and the next action. One design system per screen: Material is the default in Flutter.

| Need | Use | Not |
|---|---|---|
| Low-priority message, optional undo | Snackbar: one at a time, one action at most | Dialog |
| Blocking decision | Dialog (or alert on iOS) | Snackbar |
| Choice among actions | Bottom sheet with a menu (or action sheet on iOS) | Alert |
| Two opposing states | Switch (or toggle on iOS) | Toggle for a list |
| One mode from a small set, within a view | Segmented control, five segments at most on a phone | A tab bar (tabs are peer navigation) |
| Supplementary options | Chips: assist, filter, input, suggestion | Replacing a primary action |
| Find in a large set | Search bar in the view; search app bar for global search | Hidden search |
| Extra actions on a list item | Visible overflow on the item; a context menu as a shortcut only (HIG, L44) | A context menu as the only path |

- Snackbars and alerts are not for information without an action; give non-actionable news in context.
- A tab bar navigates between top-level sections and carries no actions.
- Start search as the person types; say in the placeholder what it searches.
- Keep each list element in the same position in every item.
- One filled button or one FAB for the main action; move low-priority actions into a menu or icon buttons.
- A card holds one topic; use spacing or dividers when a card adds nothing.
- Pick one of each choice control per screen and keep its meaning the same everywhere.
- Brand distinctiveness coexists with Material defaults [frontend-design (verified against the local plugin copy), design principles; the Flutter parts come from `flutter-design-system`]: derive `ColorScheme.fromSeed` from the brand seed; choose curated font families and set them in `textTheme`; put brand-only tokens in a `ThemeExtension`. Material supplies structure and roles; the brand supplies the seed, the type and the extra tokens.
- Action labels state what happens ("Save changes", not "Submit") and keep the same name through the flow (a "Publish" button leads to a "Published" message) [frontend-design (verified against the local plugin copy), writing]. For pt-BR text use `ux-copy-ptbr`.

**Segmented control (decided, see references/audit-decisions.md §1):** segmented controls choose a view or filter within one screen (max five segments); tabs group peer sections; a select replaces the segmented control on narrow screens. The Android translation rule in `references/material-android.md` applies only when the control switches between sections of the app.

## 10. Platform rules (summary; detail in references)

- `[iOS / HIG]` default button on the trailing side in alerts; Dynamic Type; badges only for unread counts; permission requested in context.
- `[Android / M3]` navigation bar 3 to 5 destinations; rail on large screens; predictive back with an 8 dp margin; edge-to-edge with insets; passkeys as the default sign-in (Android, L131); text in sp (Android accessibility, L118).
- `[iOS / alert]` Cancel on the leading side and the default button on the trailing side (HIG, L75). Alerts only.
- `[Fluent iOS / navigation bar]` Back top left, Done or Save top right (L165). The navigation bar only, not alerts.
- `[Web / Vanilla]` notification copy: title a verb phrase, 3–6 words per line (L175). Web UI notifications only.
- `[Android / system notification]` content title up to 30 characters; content text up to 40 characters (L127). Android system notifications only; not web UI copy.
- `[Fluent 2]` (reference, not applied on mobile) spacing in 4 px steps; breakpoints in `fluent-canonical.md`.

## Supplementary rules (restored from the audit)

**Procedure and scope**
- Before building a list, detail or settings screen, decide the pattern in the handoff: list-detail or route pattern for compact widths, sections and whether they fit one column. A missing answer is a medium finding.
- Ask the reference questions one per flow, in small rounds, with the question tool when there is one. Leave criteria and likely problems out, record the answers as given, and state what the person did not walk.

**Layout and panes**
- Material 3 has three canonical layouts: list-detail, supporting pane and feed. A supporting pane sits beside content at expanded (about 70/30), and below the content or in a bottom sheet at compact.
- The third pane at extra-large is a project decision. Record it and revisit it with a trial before changing it.
- The expanded rail can extend, or become a permanent drawer.
- At each breakpoint change, answer five questions: what is revealed, how the screen is divided, what is resized, what is repositioned, what is swapped.
- Keep text at 40–60 characters per line at every breakpoint.
- When a supporting pane repeats a conversation, show a pointer to it, not a copy.
- Do not gate panes on pointer kind. The third pane's touch targets are 48 dp.
- The selected row in a list stays highlighted. On compact, going back restores the same scroll position and selection.
- Record the list width and the minimum detail width as project choices. Apple's one-third default applies to the tvOS section only.
- The expanded rail opens from a menu icon.
- Primary tabs sit under the app bar. Secondary tabs set hierarchy inside the content area.
- NN/g (2015, L31): hidden menus were used in 27% of desktop tasks against 48% for visible navigation, and tasks took at least 39% longer. Choose the container by what the user must reach, not by the space it saves.
- The drawer also closes on a swipe to its anchored edge.
- Sidebar: remember the collapsed state per device only if the product asks. Under reduced motion, the change is immediate.
- Splitter: fixed proportions per breakpoint; the size is kept per screen. APG keys (L35): arrows move it; Enter collapses or restores the primary pane; Home and End go to the limits; F6 cycles panes (optional). Role `separator` with `aria-valuenow`, `aria-valuemin`, `aria-valuemax` and `aria-controls`. The APG task force has not finished review; test in the app.
- Label each width level as "read" (checked in a source) or "choice" (a project decision). Check framework defaults in the Flutter version the project uses.

**Width limits (the table in §1)**
- Text fields are bound by the 480 dp column; a short value gets a narrower field.
- A button is constrained or placed beside other content, and never wider than the column.
- A basic dialog gets only a minimum from the framework by default: set its constraints in the dialog theme.
- A basic dialog starts at medium; a full-screen dialog is for compact only.
- Date and time pickers keep their framework sizes; do not scale them up on large windows.
- Date picker form: dialog on compact; docked on medium and expanded.
- Date range picker: full screen on compact (recommended). From 600 dp, at most 560 dp wide. Below 480 dp of height, keep it full screen.
- A search field in the app bar fills up to 312 dp, then takes half of the extra space.
- The app bar is uncapped; aligning its title and actions with the content column is optional.
- A snackbar from medium (600 dp+) is sized to its text, with a maximum width of 480 dp, one line, away from the edges, and disappears by itself.
- An inline banner sits in the same column as the content, at most 840 dp.
- Widths that depend on the window go in one shared helper.
- When the content column is capped, align the app bar title and actions with it; the bar background spans the window.
- A theme-level dialog maximum reaches the framework's picker dialogs. A full-screen range calendar needs a dialog theme without that maximum. Test each picker with the theme applied, including compact and landscape.
- Test each capped element at 360, 700, 1280 and 1700 dp, and measure the rendered width.

**Tokens, consistency, usability**
- The type scale uses one title family and one body family.
- Check each screen against the other screens of the same flow for consistency.
- Nielsen 3: the exit of every destructive or multi-step action is visible.
- Nielsen 6: nothing needs memory from a previous screen.
- Section 8: take the audience's devices and connections from current data for the product; assume phone only when there is none.
- Section 9: Apple HIG rules are general principles, not a second design system on the same screen.
- Section 9 table: an icon button for search when search is secondary; the tab bar stays visible and carries no actions, which belong in a toolbar.

**Colour, motion, buttons, feedback**
- One meaning per colour. Status and interactive colours stay consistent across the app.
- Material colour role pairs have at least 3:1 contrast. Custom components map to those roles.
- Add motion only where it supports the task. The system adjusts motion to accessibility settings.
- Material's physics-based (Expressive) motion is unavailable in Flutter. Do not promise it. Use the Flutter primitives in `flutter-design-system`.
- Keep feedback accessible through more than one channel.
- Medium FAB is recommended; small FAB is no longer recommended.

**Provenance added in this pass (original section and source tag in brackets)**
- Procedure 2 [original Procedure 2]: name the flow and task in each question; offer free text for the reported problem.
- §1 [original §1, medium]: Material list-detail shows one pane at medium and compact; a two-pane medium needs a reason.
- §1 [original §1, tabs]: the app bar avoids an overflow menu.
- §1 [original §1, pane table]: the "use" column covers phone, tablet, desktop and ultra-wide monitor.
- §1 [original §1, navigation counts]: navigation labels are required.
- §2 [original §2]: the type scale covers all `textTheme` roles.
- §9 [original §9 table]: an alert that only informs is not a dialog use; a dialog is also the wrong component for a choice among actions.

**Restored lost and changed rules (original wording kept)**
- §1 [original §1 layout]: record "no list-detail" with a reason when none applies; a missing answer is a finding.
- §1 [original §1 width table]: a menu anchor has no default maximum.
- §1 [original §1 pane table, Use column]: phone, tablet, desktop, ultra-wide monitor.
- §1 [original §1 navigation counts]: labels 1 to 2 words, never wrapped or truncated.
- §1 [original §1 bottom sheet]: 640 dp (Flutter M3 default: keep it).
- §10 [original §10 type]: test legibility in the contexts where the text is read.

**Source tags restored for kept rules (original tag in brackets; the rule is unchanged)**
- §1 phone-first [Wroblewski, 2011; L38 context].
- §1 selected row [Apple HIG, split views].
- §1 pane widths [L33, tvOS one-third rule].
- §1 navigation bar and rail counts [M3, L37, L38].
- §1 tabs and app bars [M3, L39, L40].
- §1 modal drawer [M3, L34; M3: avoid two navigation components].
- §1 splitter [L02; WCAG 2.5.7].
- §1 width table [M3 text fields; M3 buttons; M3 date pickers; M3 snackbar; Android adapt layout; Android adaptive quality, Tier 2].
- §3 overlays [L36; WCAG 2.4.11].
- §4 timing [Miller, 1968; Nielsen, 1993].
- §9 table [M3 L41–L42; HIG L43–L44].
- §9 bullets [HIG L43 snackbars; HIG L44 tab bar and search placeholder; M3 L42 list positions].
- §10 foundations [HIG L45, L46, L48; M3 L47, L49].
- §10 Expressive motion [L47].

**Final restorations (original wording and tags)**
- §1 [original §1 pane table]: expanded: list (or navigation) on the left, detail on the right; a supporting pane can collapse. Large: one or two panes, list-detail, with a supporting pane only when it can collapse. Extra-large: up to three panes: navigation, main content, supporting content (for example, a conversation list next to a chat); the third collapses.
- §1 [original §1 layout]: "A breakpoint that uses orientation is a finding (the phone in landscape gets a rail, a narrow desktop window gets a bottom bar)."
- §1 [original §1 breakpoints]: "Breakpoints are starting points. Validate each one on a real window of that width, and test the boundary values (599, 600, 1199, 1200, 1599, 1600 dp)."
- §1 width table, tags kept: text field [M3 text-fields/guidelines; NN/g web-form-design, field size; 480 choice]; basic dialog 280–560 [M3 dialogs/specs]; full-screen dialog [M3 dialogs/guidelines]; bottom sheet 640 [M3 bottom-sheets/specs; Android adapt layout]; side sheet 400 [M3 side-sheets/specs]; search bar 360–720 [M3 search/specs]; search field in app bar 312 dp and uncapped app bar [M3 app-bars/guidelines]; menu 112–280 [M3 menus/specs].

## Output

Findings by priority (high, medium, low), each with file:line, the reference (section, WCAG number or heuristic number) and status (`PASS`, `FAIL` or `NOT VERIFIED`).
