# Fluent 2, Canonical and Microsoft Learn (reference for ui-ux-pillars)

Reference only: not applied to mobile screens. Load when a desktop or cross-platform comparison is requested. Source tags (L..) are in `docs/LITERATURE.md`.

## Layout, spacing, accessibility (Fluent 2 and Canonical, L146–L148)
- Spacing ramp in multiples of 4 px (2, 4, 6, 8, 10 and so on). Space groups content; more space means a weaker relationship. Extra space gives importance. Use space rather than dividers.
- 12-column grid; gutters and margins change by breakpoint. Fluent breakpoints: small 320–479, medium 480–639, large 640–1023, x-large 1024–1365, xx-large 1366–1919. Responses: reposition, resize, show more or less.
- Contrast: text 4.5:1; large text 3:1; interactive and non-text 3:1 against adjacent colours.
- Focus follows a Z pattern and is not lost when a temporary UI closes. Content reflows without horizontal scrolling at high zoom, in both orientations.
- Plain, concise, consistent words; short sentences.
- Canonical: WCAG 2.1 AA, an accessibility report tool, WAI-ARIA practices; hide decoration from assistive technology.

## Microsoft Learn: breakpoints and responsive techniques (L151, L152)
- Design for the app window, not the physical screen. Width classes: small below 640 px, medium 641–1,007 px, large 1,008 px and above.
- Techniques: reposition, resize, reflow, rearchitect.
- On small windows show the minimum metadata; more detail on larger windows.

## Fluent 2 Android (L157–L161)
- Buttons: one primary button per layout; accessible label starts with the visible label's first word; icon-only needs a label; one active verb; text labels on menu FABs; FAB briefly disappears when moving between tabs.
- Progress: only for work longer than a second; shimmer for known structure that does not block; determinate preferred; do not switch the indicator type; short screen-reader label without a full stop.
- Avatars: circle for a person, square for a group; overflow avatar with the hidden count; presence badges and activity rings optional.
- Shimmer: reflects only consistent structure; not for long loads.

## Fluent 2 iOS and Microsoft content spacing (L162–L173)
- Navigation bar: Back top left; Done or Save top right; segmented control flattens complex hierarchies; enough contrast for white text on gradients.
- Segmented control: one selected option; not for actions or navigation; five segments at most on a phone; concise labels; no mixed text and icon segments.
- Text field: validate per character, on blur or on Return; placeholder is a hint, never required information; helper text states the format; long input uses a text view.
- Button: one primary per layout; native positions.
- Progress and loading: determinate for long processes; consistent placement; shimmer does not animate under Reduce Motion.
- HUD: modal and centred for quick user-started tasks.
- Tooltip: plain, non-essential; no end punctuation unless a full sentence.
- Card nudge: dismissible; never for status or feedback.
- Microsoft content spacing: 8 epx between buttons and header; 12 epx control to label; 16 epx control to expander; Body and Caption for lists; 32 epx icons.

## Desktop references, not applied (L150, L154, L155)
- Title bar: 32 px high; 48 px with a search box; back button 16 px; title truncates with an ellipsis; caption buttons always visible.
- App silhouettes: top navigation shares a row with commands; left navigation; tab view integrated with the title bar; margins vary (56 epx for media, 12 epx for editors).
- NavigationView (desktop): Auto mode moves from the expanded left pane (from 1,008 px) to icons only (641 px) to a menu button only (640 px and below). Two levels of hierarchy are ideal. Selectable parents suit the expanded pane, because the compact pane needs a trip to the parent. Narrow top navigation switches to a minimal pane rather than an overflow menu. Code samples were not recorded.
- Compact navigation pane (NavigationView): icons only; overlays the content when opened [§38, L150].

## Restored from the audit (original section and Fluent or Microsoft tag in brackets)

- Focus follows a Z pattern (left to right, top to bottom) [§46, L147].
- Text field placeholder has no full stop [§49, L164].
- Tooltip: no end punctuation unless the tooltip is a full sentence [§49, L171].
- Card nudge: shown at the top of the screen, beneath the navigation bar [§49, L172].

## Restored changed wording

- Avatars, original wording: an overflow avatar opens the full list of people [§48, L159, L160].

## Final restorations: exact original wording (section and tag in brackets)

- Progress, iOS [§49, L166]: "Indicators only for work longer than a second; for long processes, use a determinate bar."
- Tooltip [§49, L171]: "Plain text, non-essential, to teach or explain. Limit it to the essentials; no end punctuation unless it is a full sentence."

## Scope tag (this branch)

- [Fluent iOS / navigation bar] Back top left, Done or Save top right (L165). Applies to the navigation bar only, not to alerts (apple-hig.md, [iOS / alert]).
