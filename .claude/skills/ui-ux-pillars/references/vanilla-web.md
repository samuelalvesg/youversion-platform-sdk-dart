# Vanilla Framework rules (reference for ui-ux-pillars)

Web only. Load for web UI review. Values are the web framework's, not mobile rules. Source tags (L..) are in `docs/LITERATURE.md`.

## Accessibility and copy (L174, L175)
- WCAG 2.2 AA. Text contrast 4.5:1; other elements (icons) 3:1.
- No flashing above 3 flashes per second.
- Interactive targets at least 24 px, or enough space around them.
- Audio or video longer than 3 seconds: no autoplay; must be pausable or mutable.
- Keyboard: every interactive element reachable; focus visible; no traps; a dialog takes focus on open, returns it to its trigger on close, closes with Escape.
- Skip link first; unique, descriptive labels; sequential headings; `lang` attribute on the html element.
- Text wraps at large sizes, at 200% zoom and in resized windows.
- No meaning by colour alone.
- prefers-reduced-motion: large shifts, parallax, carousels, spinners and auto-looping stop.
- Tooltips on hover also show on focus.
- Errors announced to assistive technology.
- Copy: most important information first; short words; sentence case; avoid "please" and "thank you"; inclusive language; no "see" or "view" as ableist wording.
- Abbreviations: write "for example", not "e.g."
- Alt text under about 125 characters; empty alt for decoration; logos use the brand name only.
- Buttons: start with a verb; three words or fewer.
- Links: specific, never "learn more" or "click here".
- Errors: do not blame; say what went wrong; short verb-first fix.
- Notifications: title a verb phrase without punctuation; body 3–6 words per line, at most three lines.

## Components (L179, L180)
- Tooltips explain a concept only; never hide needed information in them; a disabled element says why it is disabled instead.
- Segmented control: select on narrow screens.
- Modal trigger ends its label with an ellipsis.
- Empty states cover no content, an empty result after an action, and an error; each guides the next step.
- Notifications: four severities (information, caution, negative, positive); dismissible; optional timestamp and actions.
- Interactive chips and links never contain other interactive elements; read-only status uses a read-only chip.
- Grid: 4 columns below 620 px; 8 columns above 1036 px (4.18.0).
- Layout patterns use fixed column ratios; some pages marked "Work in progress". Linked logos need an aria-label per link.

## Forms, tables, colour, text (L185–L187)
- Validated inputs mark errors with `aria-invalid` (WCAG 3.3.1); show the error in text as well as colour.
- Disabled inputs dim to 0.5 opacity; check the dimmed label still meets 4.5:1 before relying on it.
- Sortable headers are real buttons, working with Enter and Space.
- Small screens: a table can become a card view, with a label on each cell.
- Semantic status set: negative, caution, positive, information. Vanilla's values are a reference; mobile keeps its brand palette.
- Visually hidden content stays available to screen readers.
- Running text about 90 characters per line in Vanilla; the core skill uses 40–60, ceiling 80.

## Layout and motion (L181–L183, L188)
- Application layout: side navigation 3 rem collapsed, 15 rem expanded; collapses at 620 px, expands at 1036 px; `header` landmark for the bar; one `main`; `aside` landmark.
- Documentation layout: fixed sidebar that moves off-screen with a toggle at smaller breakpoints.
- Fluid breakout: one column below the large breakpoint; three above.
- Brochure layout: 4, 6 or 12 columns; widths in 25% steps (50/50, 25/25/50, 25/75).
- Animation durations: 0.1 s snap, 0.165 s fast, 0.333 s brisk, 0.5 s slow, 1 s sleepy; static changes shorter than motion; reduced motion sets animations and transitions to none.

## Settings and migration (L176–L178, L190)
- Breakpoints: 460, 620, 1036 and 1681 px (x-small, small, large, x-large).
- Spacing: 0.5 rem (8 px) baseline grid.
- Typography: Ubuntu typeface; weights 100, 180, 275, 400, 550; eight-step modular scale from 1 rem.
- v4 migration: no breaking SCSS or component removals, but visual differences are likely and must be QA'd on every screen.
- Code blocks. Wrap long code only on purpose (L181). Web-only, not integrated further.
- Code: inline code in `code`; blocks in `pre` with at most two per snippet.
- Notifications: the primary action matches the title; cancel is the secondary action [§50, L175].

## Scope tag (this branch)

- [Web / Vanilla] Notification copy: title a verb phrase with no punctuation; 3–6 words per line; at most three lines (L175). Web UI notifications only; Android system notifications are in material-android.md.
