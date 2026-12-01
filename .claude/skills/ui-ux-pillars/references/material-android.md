# Android Material guidelines (reference for ui-ux-pillars)

Load only when Android is in scope. Source tags (L..) are in `docs/LITERATURE.md`. Material 3 window classes and component sizes are in the core skill (§1); this file keeps the Android-only rules.

## Accessibility (L118)
- Text in sp; body at least 12 sp.
- Text-to-background contrast 4.5:1 or more; surface-to-element 3:1 or more.
- Links and actions carry more than one visual cue.
- Touch areas at least 48 dp, even when the visual element is smaller.
- Screen readers: semantic properties; icons and images have text; decorative items null; group blocks so people can skip.
- Do not rely on gestures alone: every action has a button or accessibility action, for switch and voice access.

## System bars and grids (L119, L120)
- Transparent or translucent bars; content behind them; window insets so content is not covered; icon style set for contrast.
- Translucent bar over scrolling content; transparent when content does not scroll.
- 8 dp grid for layout and spacing; 4 dp for small elements such as icons. Sizes in dp, text in sp.
- Size classes: compact, medium, expanded. Ratios 16:9, 3:2, 4:3, 1:1, 3:4 and 2:3 for images and surfaces.

## Adaptive layout, navigation, predictive back, settings (L121–L124)
- Decide by window width first, then height. Reflow, reveal and presentation change; no portrait-only lock.
- Cap content width; a bottom sheet may become a side sheet; think in panes; foldable cover screens are layouts too.
- Navigation bar: three to five destinations. A drawer holds more but is harder to reach on compact. Rail on large screens, not a bottom bar.
- Predictive back: show the destination during the swipe; the swipe can cancel and return the content; custom animations keep an 8 dp margin and a minimum scale of 90%.
- Settings: respect system choices; do not override accessibility; few and infrequent settings; frequent actions where they apply. Group 15 or more under subscreens, with the same term in the label and the title. Labels brief, starting with the key word; avoid negatives ("Block", not "Don't"); impersonal nouns ("Notifications").

## Edge-to-edge, onboarding, notifications (L125–L127)
- Edge-to-edge: backgrounds and scrolling content under system bars; no tap targets under insets that conflict with gestures; inset critical UI from cutouts; translucent status bars over scrolling content.
- Onboarding: ask only for critical information, in context; permission priming (explain when needed, not all at launch); biometric prompts and autofill for sign-in; a short welcome over a long walkthrough; recovery easy to find; password requirements up front; never pre-fill a password on reset; cap form width on large screens.
- Notifications: permission before non-exempt notifications; link to settings; never for cross-promotion, to people who never opened the app, as the main channel, or to pull people back without value. The tap opens UI related to the notification. Collapsed: app icon, header, timestamp, content. Content title up to 30 characters without the app name; content text up to 40 characters, not repeating the title. Expanded: at most three actions, none repeating the tap. A foreground service shows a non-dismissible notification with a stop action.

## Colour, components, help, passkeys (L128–L131)
- Small palette, one meaning per colour; never red and green alone; repeat the pattern with text or icons.
- Vibrant primary for the most important action; muted elsewhere; tonal palettes; container and "on" role pairs; static fallback scheme without dynamic colour.
- Component groups: navigation (bar, drawer, tabs, top and bottom app bars), selection (checkboxes, radio buttons, chips, switches, sliders), text input (text fields).
- Help: secondary (overflow menu, drawer bottom or settings); labels "Help" and "Send Feedback".
- Passkeys: default sign-in through the Credential Manager; offer at creation, recovery, after password sign-in and in settings. Labels "Create a passkey" and "Sign in" (not "Log in"); no separate button per method; explain as "sign in with your screen lock"; confirm creation; settings show the password manager and each passkey's creation date.

## Layout structure (L132–L134)
- Anatomy: system bars, navigation area, body; the body continues under the navigation area and stays inside system-bar insets.
- Margin 16 dp for compact; grows on larger screens; content and actions inside margins; column grids; baseline grid for spacing; no over-fine grids.
- Containment: build containers first; cards for highlights, spacing or dividers otherwise; choose a one-dimensional or two-dimensional layout per element.
- Describe custom layouts: alignment, constraints, image fit.
- Honour cutouts, edge-to-edge insets, the keyboard and system bars.

## Common layouts and immersive content (L135, L136)
- List-detail: on compact show either list or detail.
- Feed: lazy lists or grids with consistent spacing.
- Supporting content: bottom sheets; panes on larger screens.
- WebView: standard browser first; in-app WebView only when needed.
- Immersive mode: tapping reveals controls and system bars; never hide system bars permanently on a personal device; scrim behind text over media; combine with picture-in-picture or casting.

## Images, postures, themes (L137–L139)
- Vector first (SVG or Vector Drawable); raster per density bucket; icon padding keeps 48 dp touch areas; no text in image assets; scrim between images and text; lowercase names with a prefix such as "ic_".
- Do not lock portrait; support landscape; think in panes; foldables are hinge-aware; navigation rail on a cover screen.
- Follow system light or dark, dynamic and contrast settings; custom theme as fallback; check contrast in every theme; do not lock light.

## Live updates, widgets, picture-in-picture (L140–L143)
- Live updates: finite, user-started tasks with a clear end; not for bundled information from several apps, recommendations, or bespoke animation.
- Widgets: one primary use case; test several sizes and form factors including Android Auto; a preview matching the size; no size change when dropped; car-widget lists do not scroll; checklists need clear targets.
- Widget sizing: adaptive, with breakpoints and responsive containers, not fixed squares; Material colour roles; dark theme.
- Configuration: ask at placement when the widget is empty without it; otherwise later; do not cancel placement if configuration is incomplete; show an empty state.
- Picture-in-picture: declare support; hide the UI and keep playback; no seamless resize for non-video; minimal UI; source rectangle hint; swipe down removes the window.

## Glossary and translating from iOS (L144, L145)
- CTA: the primary action the person should take. Canonical layouts: reusable compositions for common sizes. A task: a sequence of activities on the back stack.
- Translating a design: primary navigation at five items or fewer on parent views; secondary items (profile, settings) in the top app bar; navigation drawer or rail where the design has one. iOS sheets become full-screen dialogs or bottom sheets; action sheets become bottom sheets; alerts become system dialogs. Do not use list indicators; keep the 8 dp grid.
- **Explicit exception to the core rule (segmented control; status: decided, see audit-decisions §1):** this file says "turn segmented controls into tabs" when translating from iOS. The core §9 rule keeps segmented controls for in-view choices and tabs for navigation. Apply this translation only when the segmented control switches between sections of the app; keep it as a segmented control when it chooses a view mode within one screen.
- Style: keep platform colour, type, icons and motion; Roboto default font; Material icons; ripple feedback; a one-sheet style guide can serve both platforms.

## Restored from the audit (original section and Material tag in brackets)

- Accessibility colour: use the Material accessible colour system [§36, L118].
- Edge-to-edge: solid app bars and carousels may draw into display cutouts [§39, L125].
- List-detail examples: messages, contacts and file browsers [§42, L135].

## Restored lost rules and changed wording

- Settings: the same term in the label and the title [§38, L124] (kept above).

## Final restorations: exact original wording (section and Material tag in brackets)

- Grid [§37, L120]: "Write sizes in dp and text in sp, never in pixels."
- Adaptive layout [§38, L121]: "Decide by window class width first, then height."
- Safe areas [§41, L132]: "Honour display cutouts, edge-to-edge insets, edge displays, the software keyboard and the system bars."

## Scope tag (this branch)

- [Android / system notification] Content title up to 30 characters; content text up to 40 characters, not repeating the title (L127). Android system notifications only; web UI notification copy is in vanilla-web.md.
