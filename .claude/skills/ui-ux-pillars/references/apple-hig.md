# Apple HIG rules (reference for ui-ux-pillars)

Load only when iOS, iPadOS, macOS, visionOS or watchOS is in scope. Source tags (L..) are in `docs/LITERATURE.md`. Mobile rules here are used as principles beside Material; one design system per screen.

## Patterns: onboarding, data entry, loading, drag and drop, accounts, help (L50, L51)
- Onboarding: fast, optional, after launch; teach by doing; postpone setup; sensible defaults.
- Data entry: ask for nothing the system can supply; prefill defaults; verify as entered; Next or Continue disabled until required data is present.
- Loading: placeholders replaced as content arrives; keep the app usable meanwhile; no indicator where content can appear at once.
- Drag and drop: within one container it moves; across containers it copies; support multi-item drags; prefer undo.
- Accounts: require an account only when the core function needs it; delay sign-in; explain the benefit. Offer deletion in the app, or link directly to a web page for it. Deletion and web feel the same. Sign in with Apple: revoke tokens on deletion. Explain legally required retention. Never call authentication a "passcode".
- Help: tie to the task; inline for one or two steps, tutorial for multistep goals; tips are one or two action-oriented sentences, shown only to people who can use them.

## Undo, settings, notifications, sharing (L52–L54)
- Undo: describe what will be undone; standard symbols; toolbar placement; no redefined standard gestures.
- Settings: system settings for global options; in-app settings for general, rarely changed options; task options inside the task.
- Notifications: permission before any; respect Focus and scheduled delivery; lowest interruption level; critical level for urgent health or safety only.
- Sharing: system share sheet; short phrases that state the permission.

## Haptics, files, search, multitasking (L55, L56)
- Haptics: short, for discrete events, matched to the animation; avoid overuse. The best haptic is one people notice only when it is off; long-running haptics dilute the feedback [§13, L55].
- Files: create and open from menus and shortcuts; preview even unsupported files.
- Search: broader scope, narrowed by the person; tokens filter; suggestions; a way to clear history.
- Multitasking: save and restore context at any time; pause what needs attention when people switch away.

## Components and gestures (L57–L59)
- Menus: short labels, no articles ("View Settings"); unavailable items dimmed; an ellipsis means more input is needed.
- Pop-up buttons: flat, mutually exclusive options; pull-downs for actions, multi-select or submenus; a useful default.
- Sliders: minimum leading, maximum trailing; live feedback; horizontal for fixed ranges.
- Steppers: show the value next to them; pair with a field when values vary widely.
- Icons: one concept each; SF Symbols or a consistent set.
- Page controls: only for ordered pages; centred at the bottom; at most two indicator images.
- Share actions: system button; short verb titles without the product name.
- Gestures: more than one way to perform each important action; custom gestures discoverable and never the only path.

## Materials, containers, layout components (L60–L62)
- Materials: separate foreground from background; Liquid Glass floats over content for controls and navigation; keep text legible.
- Status bar: keep it readable; blurred edge behind it; hide briefly for full-screen media only.
- Labels: static text; a button label states the action.
- Tab views: closely related, mutually exclusive panes; short noun labels; not switched by a pop-up button.
- Collections: standard row or grid; a table for text; padding so items are easy to reach.
- Boxes: group related content; small relative to the container; no nesting.
- Full screen: offer for focus tasks; the person chooses when to exit; pause media on exit; hide toolbars only if a familiar gesture restores them (L62).

## Accessibility, writing, privacy, toolbars, launch (L63–L67)
- Contrast: WCAG or APCA for text and icons; a thin weight needs a larger size.
- Writing: a voice and a term list; button labels are verbs; never "Click here"; avoid clever labels.
- Privacy and permissions: ask only for the data needed, in context; purpose string as an active sentence saying how and why.
- Pre-alert screen: a custom screen before the system alert when context does not explain the request.
- Toolbars: title, navigation and actions; define overflow as width shrinks; acts on the view, while a tab bar navigates.
- Shortcuts: do not repurpose standard ones.
- Launch screen: instant; no text, no branding.
- Text views: long or editable text; Dynamic Type supported.

## Scrolling, app icons, image views (L68–L70)
- Keep default scroll gestures; make scrolling obvious.
- Scroll to off-screen selection or insertion point; only as far as needed.
- App icon: readable at a glance on Home, in search, notifications and share sheets.
- Image views: display only; a tappable image is a button that shows the image.

## Disclosure and popovers (L71, L72)
- Disclosure: hide details until they matter; the disclosure control states collapsed or expanded.
- Popovers: small information or few related tasks; arrow at the origin; never for warnings; not in compact layouts.

## Buttons, alerts, sheets, toggles (L74–L77)
- Buttons: a set of choices at the same size; the preferred one highlighted; the primary role goes to the likely non-destructive choice (answers Return); never to a destructive action; loading indicator inside the button.
- Alerts: the title says what happened and why, in one or two lines; button titles name the action ("Delete"), not "OK"; default on the trailing side, Cancel leading; destructive style only for an action the person did not deliberately choose.
- Sheets: one at a time; non-modal for supplementary controls; a dismiss that does not depend on Done; large detent by default on iPhone.
- Toggles: two opposing states; checkbox for hierarchy; radio for more than two exclusive options; label an unclear group.

## Tab bars, search, feedback, adaptation (L78–L81)
- Tab bar: sections people use most; badge only for critical information; five or fewer tabs by default.
- Search: broad scope, narrowed; tokens; suggestions; placement depends on space.
- Feedback: confirm significant completions; say why a command cannot run.
- Adaptation: Dynamic Type; stack vertically at large sizes; never crop text; scroll edge effect under controls.

## Size classes, safe areas, grids (L82)
- Size classes: layout by available space per axis, not device or orientation; check every combination.
- Safe areas: status bar, toolbars and hardware features never cover content; standard margins.
- macOS windows: keep controls away from the bottom edge.
- tvOS grids: unfocused width 860 pt, horizontal spacing 40 pt, minimum vertical 100 pt.
- visionOS: resizable; centred content; minimum and maximum sizes; supplementary content in an adjacent window.
- watchOS: at most three glyph buttons, or two text buttons, in a row.

## Progress, text fields, pickers, lists (L83–L86)
- Progress: switch indeterminate to determinate once the duration is known; never switch between spinner and bar; describe the task briefly; a spinner is for background work or small areas, and is not labelled.
- Refresh: pull-to-refresh and automatic updates.
- Text fields: use them for small input (HIG, L48).
- Text fields: clip, wrap or truncate on purpose; matching keyboard type; a clear button for quick clearing (L84); a list of options over free text where possible.
- Lists: limit rows; most relevant first.

## Notifications content, actions, badges, watch (L87)
- Content: no app name or icon in the body; a sound is never the only signal.
- Actions: short title-case terms; no action that only opens the app; prefer non-destructive.
- Badges: only the unread count; never scores or prices; never the only way to show important information.
- Watch: no sensitive text in a short look; no custom actions beyond four in a long look.

## visionOS and games, cross-platform (L88, L89)
- Do not rely on colour alone; text alternatives to audio and video; customisable text size, control mapping and motion intensity.
- Defer permissions to the moment the feature is used.
- Touch targets: 44x44 pt iOS default; 28x28 pt minimum for games.
- Comfort: content in the field of view; avoid jarring motion.

## Focus, Action button, Apple Pencil (L90–L92)
- Focus: shows the item an input will act on; focus ring for fields, highlight for rows; keep the system focus order.
- Action button: title case, starts with a verb, present tense, three words at most.
- Apple Pencil: a mark starts on touch with no mode first; pressure and tilt give simple continuous changes; hover only as a preview; double tap and squeeze never destructive; Scribble where text entry is natural; no autoscroll while writing.
- Pointing devices: not read in full; no rule recorded.

## Pointing devices (L93)
- Modifier keys give the same result with touch and pointer.
- System pointer effects for standard elements; no decorative effects.
- Hit regions: about 12 pt padding around bezelled elements, about 24 pt around others.
- Hidden controls: reveal on touch only when essential; hide again after use.

## Dark mode and branding (L96, L97)
- Follow the system appearance; no app-only appearance setting; check both modes.
- Contrast at least 4.5:1; aim for 7:1 for custom small text; soften large white backgrounds in dark mode.
- Accent colour sparingly (primary actions, status); system fonts for body text.
- Familiar components, kept in size and placement. Branding never takes space from content.

## Right-to-left (L98)
- Standard components flip by themselves; flip progress and sliders; never flip digits.
- Align text to the reading direction; the same alignment across a list.
- Flip directional icons; do not flip photos, logos, or universal signs such as the checkmark.

## Inclusion and plain language (L99)
- Plain, direct words; define technical terms or avoid them; "we" only for the company.
- Avoid gendered wording and avatars; inclusive options when gender must be known.
- Security questions: universal prompts, not culture-specific ones.
- Show a range of people and places; avoid stereotyped roles.
- Disability is a spectrum; put accomplishments before a disability. Do not assume a disability stops someone from using the app.
- Prepare for other languages before translating; check colour meaning per locale.

## Sensors and nearby devices (L100)
- Motion data: only for a tangible benefit; explain in the permission copy.
- Nearby interactions: permission; session-only random identifiers; never the only way to finish a task.
- Feedback mixes visual, audible and haptic to suit the context. Visual when the person looks at the screen; audible and haptic when they look at the room (HIG, L100).

## Images and resolution (L102)
- Bitmaps at each scale the platform uses (iOS @2x and @3x; iPadOS @2x; tvOS and macOS @1x and @2x); design low and scale up; vector where possible.
- De-interlaced PNG for bitmap art; optimised JPEG for photos.
- Essential content inside the safe zone of cropped images.

## Symbols and icon states (L103)
- Variant shows the state: slash for unavailable, fill for selected.
- Variable colour shows change; hierarchical rendering shows depth.
- Animate only when it says something.
- Custom symbols have accessibility labels.

## System surfaces: shortcuts, snippets, controls (L106–L108)
- Shortcuts: for the most common tasks; short activation phrases; ask only for missing information; put critical information in the full dialogue text.
- Snippets: no taller than 400 pt; legible in both appearances; deep link for detail.
- Controls: only for an action that saves a visit; a symbol for both toggle states; redact sensitive values on a locked device; authenticate security-affecting actions.

## Widgets (L109)
- One simple idea tied to the app's purpose; no copy of the app icon.
- Let the system refresh dates; show last-updated time when people check more often than it refreshes; animation up to two seconds.
- Standard margin 16 pt (11 pt for grouped content); text 11 pt or larger; never rasterised text; Dynamic Type from Large to AX5.
- Deep link to the exact content; few, large targets.
- Full-colour images only for media; semantic colours that work in light, dark, tinted and clear.

## Live Activities (L110)
- Only for tasks with a clear start and end, lasting a few hours at most; update only on change.
- End when the task ends; custom dismissal of 15 to 30 minutes is usually enough.
- Innocuous summary on the Lock Screen; sensitive detail behind a tap.
- At most one interactive element; an in-app control to turn it off.
- Compact and minimal views fit a 28 pt circle; 14 pt margin on the Lock Screen; check Night Mode contrast.

## Restored rules from the audit (L..: see `docs/LITERATURE.md`)

**Navigation and layout**
- Sidebar: consider letting people hide it; at most two hierarchy levels (L33).
- Most important content at the top and leading side; layout supports right-to-left (L45).
- Size classes: keep the device idiom recognisable; with more space a tab bar may become a sidebar (L82).
- Hierarchical navigation uses a sidebar or split view, not page controls (L58).

**Sheets, pickers, lists, buttons, toggles**
- A sheet holds a scoped, closely related task; a modal presentation only when content must block the view (L46).
- A short list fits a pull-down button; a very large set fits a list (L46).
- A medium detent lets content be shown in stages (L76).
- Prefer text in lists; groups and headers for hierarchy (L48).
- Text fields: the placeholder never replaces the visible label; a secure field for passwords (L48).
- Toggles: no text label when an icon already says what the button does (L77).
- Alerts: never "Error" or a bare code as the title (L75).
- Menus: a menu with only unavailable items stays openable (L57).
- Sliders: circular for values that repeat (L58).
- Icons: use a selected-state variant only when the system does not provide one (L58).
- Image views: for icons, use a symbol or interface icon instead (L70).
- Disclosure: most-used controls always visible at the top; advanced options collapsed by default (L71).
- Sharing: keep custom sharing choices minimal and grouped (L54).

**Behaviour, feedback and notifications**
- Multitasking: no notification for a routine task the person can check on return (L56).
- Progress: avoid "loading" or "authenticating" in task text; a spinner stays unlabelled (L83).
- Watch: critical information never only through the watch channel (L87).
- Watch: the first non-destructive action is the double-tap default (L87).
- Live Activities: do not copy the notification layout; an App Shortcut starts the activity (L110).
- Pre-alert screens: users can review and change the choice in Settings (L65).
- Scrolling: custom scrolling keeps the elastic behaviour people expect (L68).
- Focus: if the focused item disappears during discrete input, move focus nearby; otherwise hide the indicator (L90).

**Inputs and pointer**
- Pointer effects: no instructional text shown with the pointer (L93).
- Hit regions of adjacent bar buttons are contiguous (L93).
- Hidden controls: hide again after use or after a few seconds; a tap on the area reveals without activating (L93).
- Pointer hiding: hide the pointer during a trackpad gesture (L93).
- Visionos: use 3D content sparingly in a window (L82).
- Comfort: warn about unsafe use where the device demands it (visionOS) (L88).
- Perceivability: subtitles as the text alternative to audio or video (L88).

**Visual, language and symbols**
- App icon: clear edges in foreground layers; vary opacity for depth (L69).
- Dark mode: symbols adapt to mode; separate light and dark assets when one does not work in both (L96).
- RTL: increase Arabic or Hebrew text by about 2 pt next to uppercase Latin text (L98).
- Inclusion: gender-neutral symbols such as person.crop.circle for generic people (L99).
- Nearby interactions: keep the device in portrait for accurate distance and direction (L100).
- Images: place control points on whole values (L102).
- PNG that does not need full colour: an 8-bit palette (L102).
- Symbols: the view decides the default (outline or fill) (L103).

**System surfaces**
- Shortcuts: order by importance; offer a likely default when asking for missing information (L106, L107).
- Widgets: do not mirror the widget inside the app; avoid app-like layouts inside a widget (L109).
- Widget text: verb-first description; one description for all sizes (L109).

**Platform-specific sizes and grids**
- iOS type: 17 pt default, 11 pt minimum (L45).
- visionOS and tvOS grid sizes as stated in §21 of the original (L82).
- Watch: at most three glyph buttons or two text buttons in a row (L82).

**Platform-specific decisions**

## Restored from the audit (original section and HIG tag in brackets)

- Notifications: send high-value information readable at a glance [§10, L48].
- Onboarding: prefer context-specific tips to one long flow [§11, L50]. Tips are not promotional [§11, L51].
- Sharing: use the Messages integration [§12, L54].
- Search: personalise suggestions from earlier searches [§13, L55].
- Pop-up buttons: the label predicts the options [§14, L57]. Icons: simple shapes [§14, L58]. Share: exclude system actions that do not apply [§14, L58].
- Gestures: custom gestures distinct and never the only path; shortcut gestures supplement, never replace [§14, L59].
- Materials: the regular Liquid Glass variant suits alerts, sidebars and popovers; standard materials differentiate content [§15, L60].
- Status bar: no controls show through it; a blurred edge effect behind it [§15, L60].
- Tab views: each pane is self-contained; its controls change only that pane [§15, L61].
- Keyboard shortcuts: custom ones only for app-specific commands [§16, L67].
- Scrolling: an automatic scroll follows the pointer when it leaves the view [§17, L68].
- Alerts: informative text only when it adds value [§19, L75].
- Progress: the indicator stays in one consistent place; a spinner is not labelled [§22, L83].
- Text fields: the leading end for the field's purpose, the trailing end for extra features [§22, L84].
- Pickers: compact for tight space; graphical or inline for browsing dates or ranges; a picker for medium-to-long lists; a button that opens the list for longer ones [§22, L85].
- Lists: short watch lists; short detail views; macOS columns sortable and resizable [§22, L86].
- Notification actions: each action gets a simple interface icon [§23, L87].
- Badges: update as soon as the notifications are read [§23, L87].
- Watch long look: keeps the system structure [§23, L87].
- Focus: focusing an item selects it only when that does not switch the view [§25, L90].
- Action button: drop articles and prepositions; few secondary functions; later presses continue the first [§25, L91].
- Custom pointer shapes: keep them simple [§26, L93].
- Appearance: semantic colours that adapt; system label colours for text [§27, L96].
- Branding: Apple trademarks do not appear in app names or images [§27, L97].
- Mirroring: reverse the order of numerals that show progress; keep the direction of controls that mean a real direction [§28, L98].
- Text: align a paragraph to its own language [§28, L98].
- Copy: replace colloquial expressions, which do not translate [§29, L99].
- Gender: give people tools to customise avatars [§29, L99].
- Stereotypes: avoid high-affluence settings where they do not fit [§29, L99].
- Accessibility: temporary and situational disabilities exist [§29, L99].
- Motion data: never collected just to have it [§30, L100].
- Symbol variants: enclosed shapes for small sizes [§32, L103].
- Symbol colour: check the rendering mode in each context [§32, L103].
- Symbol animation: Apple product symbols cannot be customised [§32, L103].
- Shortcuts: short, memorable activation phrases [§33, L106, L107].
- Controls: update when the state changes [§33, L108].
- Live Activities: alert only for updates that need attention [§35, L110].

## Restored lost rules and changed wording (original section in brackets)

- Adaptation: at large Dynamic Type sizes, let rows grow [§20, L81].
- tvOS grids: consistent spacing; extra space above titled rows; partly hidden content symmetrical on both sides [§21, L82].
- Action button: let the system teach the setup; do not repeat its guidance [§25, L91].
- Apple Pencil: give enough space to write; do not resize a field while the person writes [§25, L92].
- Hidden controls: do not keep them visible just for touch [§26, L93].
- Widgets: dynamic and timely content; show only what relates to the widget's purpose [§34, L109].
- Widgets: an inline accessory has one target [§34, L109].
- Live Activities: show only information related to the task [§35, L110].
- Data entry, original wording: verify values as they are entered, and give feedback at once [§11, L50].
- Settings, original wording: do not copy system settings into the app, which implies the system choice may not apply [§12, L52].
- Text views, original wording: for short text use a label or text field [§16, L67].

## Final restorations: exact original wording (section and HIG tag in brackets)

- Accounts [§11, L51]: "If the app creates an account, it must offer deletion in the app, not only deactivation; if deletion cannot be done in the app, link directly to a web page for it, easy to find."
- Privacy [§16, L65]: "Write the purpose string as an active sentence that says how and why the data is used (not 'Turn on microphone access')."
- Toolbars [§16, L66]: "Hold the title, navigation controls and actions, but not so many items that they crowd."
- Safe areas [§21, L82]: "Use the standard margins and text-width guides."
- visionOS windows [§21, L82]: "Show supplementary content in an adjacent window, not in an ornament."
- Refresh [§22, L83]: "Offer a pull-to-refresh control, and also update the data automatically; people should not have to start every update."
- Defer permissions [§24, L89]: "Ask for a permission when the feature that needs it is in use, with the reason shown in that context."
- Gender [§29, L99]: "If the product must know a person's gender, offer inclusive options and say why."

## Scope tag (this branch)

- [iOS / alert] Default button on the trailing side and Cancel on the leading side (HIG, L75). Applies to alerts only; the navigation bar rule is in fluent-canonical.md.
