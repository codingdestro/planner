# Planner UI redesign, product requirements

**Status:** Draft for review
**Date:** 2026-12-12
**Design source:** [meta_tasks_design_system.md](meta_tasks_design_system.md) and the seven screen mockups in this folder
**Supersedes:** the color and type sections of [DESIGN.md](../../DESIGN.md)

## 1. Summary

The planner moves from the indigo and amber Material defaults to the Meta commerce design language. The user sees a white canvas, cobalt primary actions, pill geometry, a two-family type system, and one tag vocabulary that runs across tasks, notes, logs, and stats.

The app also grows four navigation destinations. Tasks, Notes, Logs, and Stats replace the current three-tab bar. Tags become a first-class concept with a management surface.

## 2. Why

Three problems drive the change.

1. The current theme reads as stock Material. Task rows, cards, and buttons have no shared shape language, so the app looks like a prototype.
2. Notes and tasks use different visual grammars. Tags do not exist, so a note about a work topic cannot be grouped with the work task it belongs to.
3. The Stats screen reports counts without context. There is no streak week view, no on-time measure, and no breakdown by tag.

## 3. Goals

- Ship one visual system across all seven surfaces in the mockups.
- Make cobalt the single action color, used only on primary actions.
- Give tags one pill component and one management surface.
- Keep light and dark themes at equal quality.
- Keep every screen readable at 16sp body with 1.5 line height.

## 4. Non-goals

- Cloud sync, accounts, sharing, and notifications.
- A rich-text editor. Notes stay Markdown source with a formatting toolbar that inserts Markdown.
- New task fields beyond due time and tags.
- Photographic content, product pages, and marketing surfaces from the source design system. None apply to a planner.

## 5. Users and jobs

- A person planning the day wants to see what is due now, grouped by day, and add a task in two taps.
- A person capturing an idea wants a note that looks good when read later, with a heading, lists, and code.
- A person reviewing progress wants the streak, the week, and where the work went by tag.

## 6. Design foundations

### 6.1 Color

Use the design system tokens verbatim in light mode.

| Role | Token | Value | Use |
| --- | --- | --- | --- |
| Canvas | `colors.canvas` | `#FFFFFF` | Screen background, card surface |
| Surface soft | `colors.surface-soft` | `#F1F4F7` | Composer field, thumbnails, chart track |
| Hairline | `colors.hairline` | `#C1C7D1` | Input borders |
| Hairline soft | `colors.hairline-soft` | `#DDE3ED` | Card borders, dividers |
| Primary | `colors.primary` | `#0064E0` | Primary buttons, active nav, tag chips |
| Primary deep | `colors.primary-deep` | `#0143B5` | Pressed primary, tag chip labels |
| Primary soft | `colors.primary-soft` | `#EDF0FF` | Tag chip background, info callout |
| Ink deep | `colors.ink-deep` | `#0A1317` | Titles, task titles |
| Ink | `colors.ink` | `#1C2B33` | Body text |
| Slate | `colors.slate` | `#566065` | Section headers, supporting copy |
| Steel | `colors.steel` | `#5D6770` | Timestamps, captions |
| Disabled | `colors.disabled-text` | `#A3ADB2` | Disabled labels |
| Success | `colors.success` | `#146C2E` | Completed check, affirmative status |
| Critical | `colors.critical` | `#BA1A1A` | Overdue labels, destructive actions |

The mockups use cobalt for the app's primary action on every screen. That deviates from the source system, which reserves cobalt for commerce CTAs and uses black pills on marketing surfaces. Take the deviation deliberately. This app has no marketing surface to distinguish from, so one primary color serves the whole product.

### 6.2 Typography

Two families, both bundled as assets, no runtime font fetch. Both ship as variable fonts, so bundle one file per family and set weight with `fontVariations` rather than shipping a file per weight.

| Role | Family | Size | Weight | Line height | Tracking |
| --- | --- | --- | --- | --- | --- |
| Screen title | Spline Sans | 24 | 500 | 1.25 | 0 |
| Screen subtitle | Montserrat | 14 | 400 | 1.43 | -0.14 |
| Section header | Spline Sans | 20 | 500 | 1.28 | 0 |
| Card title | Spline Sans | 18 | 500 | 1.25 | 0 |
| Stat value | Spline Sans | 32 | 500 | 1.16 | 0 |
| Task title | Montserrat | 16 | 700 | 1.50 | -0.16 |
| Body | Montserrat | 16 | 400 | 1.50 | -0.16 |
| Body small | Montserrat | 14 | 400 | 1.43 | -0.14 |
| Button label | Montserrat | 14 | 700 | 1.43 | -0.14 |
| Caption | Montserrat | 12 | 400 | 1.33 | 0 |
| Caption bold | Montserrat | 12 | 700 | 1.33 | 0 |

Optimistic VF is proprietary and unavailable. Spline Sans stands in for display roles and Montserrat for body roles, matching both the mockups and the fallback chain in the design system.

Numbers in stat values, chart labels, and timestamps use `FontFeature.tabularFigures` so digits do not shift width.

### 6.3 Shape and spacing

| Token | Value | Use |
| --- | --- | --- |
| `rounded.lg` | 8 | Inputs, radio cards, chart bars |
| `rounded.xl` | 16 | Feature cards, stat cards, list groups |
| `rounded.xxl` | 24 | Sheets, large tiles |
| `rounded.xxxl` | 32 | Hero cards with imagery |
| `rounded.full` | 100 | Every button, every tag chip, every nav pill |

Spacing uses the 4px scale from the design system. Screen padding is 16. Card padding is 16, or 24 for stat cards. Section rhythm is 24. Minimum tap target stays 48 by 48.

### 6.4 Theme wiring

Put the tokens in `lib/core/theme/` as a `ThemeExtension` so light and dark resolve at read time. The existing static-color bug in PLAN.md section 12 is the same class of problem and must not be reintroduced for the new tokens.

- `AppColors` holds raw light and dark values.
- `AppPalette` is a `ThemeExtension<AppPalette>` exposing semantic colors, including `tagChipBackground`, `tagChipLabel`, `streakActive`, and `chartBar`.
- `AppType` exposes the text roles above as a `TextTheme` plus named extras.
- `AppTheme.light` and `AppTheme.dark` build `ThemeData` from those, setting `useMaterial3`, the filled and outlined button themes, and `NavigationBarThemeData`.

### 6.5 Dark mode

No mockup or design token covers dark mode, and the design system lists it as a known gap. The app ships dark mode today, so dropping it is a regression. Extend the token set rather than disable dark mode.

| Role | Proposed dark value |
| --- | --- |
| Canvas | `#0A1317` |
| Surface soft | `#131E24` |
| Hairline soft | `#24363F` |
| Ink deep | `#F2F6F8` |
| Ink | `#DCE5E9` |
| Steel | `#9AA7AE` |
| Primary | `#4C9BFF` |
| Primary deep | `#78B6FF` |
| Primary soft | `#132A45` |

Every pair must pass 4.5:1 for body text and 3:1 for large text and UI borders. Add `test/theme_contrast_test.dart` to assert every pair, and treat a failure as a build failure.

## 7. Screens

Every screen keeps the current Riverpod providers and route names. The change is presentation plus the tag data it reads.

### 7.1 Tasks

- App bar shows `Tasks` with the date `Today Dec 12` beneath it, and a streak badge on the right. The badge shows a flame icon and the count in `stat value` type.
- The app bar carries a `Manage tags` action and the screen carries a `New task` floating action button. The screen has no inline input field, so every task starts on the New Task form.
- Tasks group by day under `Today · Dec 12` headers with a count. Later days read `Sun, Dec 13` and `Mon, Dec 14`.
- A task row shows the title in `task title` type, the due time in `body small` steel with tabular figures, a tag pill, and an overflow menu. Complete, edit, and delete stay in the overflow menu and the checkbox.
- Bottom navigation has four destinations: Tasks, Notes, Logs, Stats, with icons `task_alt`, `description`, `history`, `bar_chart`. The active destination uses cobalt.

Acceptance criteria:

- Completing a task animates the check and keeps the row stable until the next rebuild.
- A long title truncates at two lines with an ellipsis.
- Empty days do not render a header.

### 7.2 New Task

- Fields are Title, Note, and Due. Due offers quick pills `Today`, `Tomorrow`, `Mon, Dec 14`, plus a `Due date` row that opens the date picker.
- A Tags section lists every tag as a toggleable pill in a wrap layout.
- `Create Task` is a full-width cobalt pill. `Cancel` is a ghost pill beneath it.
- Editing an existing task reuses this screen with the same layout and a `Save Task` label.

Acceptance criteria:

- Title is required. An empty title disables `Create Task` and shows no error text until the user types.
- The date picker opens on the task's current due date and never crashes for past dates, per PLAN.md section 12.
- Tags selected here persist on the task and appear in the Tasks list.

### 7.3 Notes

- Header shows `Notes` with the date and an `All Notes` count.
- Creating a note starts from the `Add note` button and opens the note editor. The list holds no inline input card.
- A note card shows the heading in `card title` type, a line of `10:15 AM · Dec 12` in steel captions, one tag pill, and an overflow menu.
- Tapping a card opens the note editor. The card has no shadow and a `hairline-soft` border on an `xl` radius.

Acceptance criteria:

- The heading derives from the first Markdown heading or the first non-empty line.
- Deleting a note asks for confirmation and keeps the list scrolled where it was.
- The list renders with zero, one, and many tags.

### 7.4 Note editor

- App bar has a back arrow, the title `Note`, and a Reading and Writing toggle using `edit` and `visibility` icons.
- A tag row sits above the content. Existing note tags render as pills with a close affordance. An inline `New tag name` field with an `Add` action creates and attaches a tag.
- Writing mode shows the Markdown source. Reading mode renders it.
- A formatting toolbar inserts Markdown at the cursor: bold, italic, bullet list, checklist, code. It sits above the keyboard and scrolls with the content.
- `Save Note` is a full-width cobalt pill at the bottom, height 48.

Acceptance criteria:

- The toolbar inserts before and after the selection and leaves the cursor between the markers.
- Reading mode renders headings, emphasis, lists, checkboxes, code, tables, quotes, and links in the new theme.
- Unsaved changes still prompt on back, per ticket 003.

### 7.5 Logs

- Filter pills read `Today`, `This Week`, `This Month`, `All`. The active pill uses ink-deep, matching `button-pill-tab-active`.
- A `Completed Tasks` header carries the count.
- A row shows a success check, the title, and `Dec 12 · 8:45 AM · Work`. The tag segment appears only when the entry has a tag.

Acceptance criteria:

- Filters are calendar based. This week is Monday to Sunday.
- Deleting an entry from the overflow menu recalculates streak and stats, per PLAN.md section 7.2.

### 7.6 Stats

- A streak card shows `Current Streak`, the count with `Days`, `Best streak: 19 days`, and a seven-check week strip.
- Four stat cards in a two-column grid show Due Today with a done ratio, Completed with a week delta, Upcoming Due with a date range, and On-Time Rate with a window label.
- A bar chart shows the week with a per-day count above each bar and a `This Week · 14 tasks` header.
- `Completed by Tag` lists up to four tags with counts.

Acceptance criteria:

- On-time rate is the share of completed tasks whose `completedAt` is on or before the end of their due day. Tasks with no due date are excluded from both numerator and denominator.
- The chart renders an empty state when the range has no completions.
- Every stat card has a semantics label that reads as one sentence.

### 7.7 Manage tags

- Presented as a sheet with a close button and the title `Manage Tags`.
- `Tag Title` is a text field. A color palette row of six swatches sets the tag color. `Create Tag` is a cobalt pill.
- `Existing Tags` lists tags as removable pills with a count. Deleting a tag detaches it from tasks and notes without deleting them.
- The empty state reads `No tags yet. Create one above to organize tasks and notes.` and includes a create action.

Acceptance criteria:

- A duplicate title is rejected with an inline message rather than a snackbar.
- Removing a tag in use asks for confirmation and states how many items it detaches from.

## 8. Components

Build these once in `lib/shared/widgets/` and reuse them. Every one takes its color from `AppPalette`.

| Component | Notes |
| --- | --- |
| `PillButton` | Variants primary, ghost, and pill tab. Radius `full`, label `button label`. Primary pressed uses `primary-deep`. |
| `TagChip` | `primary-soft` background, `primary-deep` label, `caption bold`, `full` radius, optional close action. |
| `TaskRow` | Title, time, tag chip, overflow. Whole row tap opens edit. |
| `SectionHeader` | Section title in `Slate`, optional trailing count. |
| `StatCard` | Label, value, supporting line, optional icon. `xl` radius, `hairline-soft` border. |
| `StreakCard` | Flame, count, best streak, week strip. |
| `ComposerField` | `surface-soft` fill, no border, radius `full`, 44 height. |
| `AppEmptyState` | Icon, headline, one line of copy, optional action. |
| `AppBottomNav` | `NavigationBar` with four destinations and cobalt selection. |

## 9. Markdown rendering

`flutter_markdown_plus` is already the rendering package and is now pinned at `^1.1.0`. Do not swap packages. The gap is styling.

- Build `MarkdownStyleSheet.fromTheme(theme).copyWith(...)` in `lib/core/theme/markdown_theme.dart`, sourcing every color from `AppPalette` and every size from `AppType`.
- Headings map to Spline Sans at 24, 20, 18 for h1 to h3, with `ink-deep` color and no dividers.
- Links use `primary` with an underline at 40% alpha. Blockquotes use `primary-soft` background with a 3px `primary` left border and an `lg` radius.
- Code blocks use a dark surface, 12 radius, 14 padding, and syntax highlighting through a `MarkdownElementBuilder` for `pre` backed by `re_highlight`.
- Inline code uses a chip builder, not `TextStyle.background`. Setting `background` on the `code` style also paints fenced block lines and produces black bars across the code block.
- Tables use `hairline-soft` borders, a bold header row, and 8 vertical and 10 horizontal cell padding.
- Checkbox lists render with the cobalt `fb-blue` selected state.

Acceptance criteria:

- A note containing headings, emphasis, lists, checkboxes, code, a table, a quote, and a link renders with no overflow and no unstyled construct in light and dark.
- Text scaling to 200% does not clip headings or code.
- The renderer keeps the existing safe link handling in notes_screen.dart, which allows only http, https, and mailto.

## 10. Data model changes

The mockups show tags everywhere, so the tag model is a prerequisite rather than a styling detail.

| Table | Change |
| --- | --- |
| `tags` | New. `id`, `title` unique, `color` int, `createdAt`. |
| `task_tags` | New. `taskId`, `tagId`, composite primary key, foreign keys with cascade delete. |
| `note_tags` | New. `noteId`, `tagId`, composite primary key, foreign keys with cascade delete. |
| `tasks` | Add `dueMinutes` as a nullable int, minutes from midnight, to hold the due time. |
| `log_entries` | Add `tagId` as a nullable int, so a log row can show the tag snapshot. |

Bump the schema version and write an `onUpgrade` migration that adds the tables and columns without touching existing rows. Keep the migration covered by a `sqflite_common_ffi` test that starts from the version 1 schema.

## 11. Accessibility

- Every icon-only control has a tooltip or semantics label.
- Tag chips include the tag name in their semantics, and a removable chip announces the remove action.
- The streak week strip announces one sentence, for example `Five of seven days completed this week`.
- Chart bars expose the day and count as text alternatives.
- Focus order follows visual order. The formatting toolbar is reachable by keyboard on desktop and web.
- Motion uses 150 to 250ms ease-out for surface transitions and 300ms ease-in-out for sheet and accordion expansion. Honor `MediaQuery.disableAnimations`.

## 12. Sequencing

Each phase ends green on `flutter analyze` and `flutter test`.

1. **Foundations.** Tokens, `AppPalette`, `AppType`, bundled fonts, `AppTheme`, and the components in section 8. Add a component gallery route behind a debug flag to review them together.
2. **Tags data.** Schema, migration, repository, provider, and the tag components wired to real rows.
3. **Tasks and New Task.** Rebuild both screens against the new theme and the tag data.
4. **Notes and editor.** Cards, composer, editor chrome, formatting toolbar, and the Markdown stylesheet from section 9.
5. **Logs.**
6. **Stats.** New aggregates for on-time rate, per-day counts, and completed by tag.
7. **Manage Tags.**
8. **Polish.** Empty states, dark mode contrast test, text scaling, and a full pass at 200% scale.

## 13. Risks

- **Tags are a feature, not a restyle.** Phases 2 and 7 add a data model and a screen. Reviewing this as a visual change alone will undercount the work.
- **Font assets.** Both families are variable fonts on Google Fonts, so the file count stays at two. The latin woff2 subsets measure 58 KB for Spline Sans and 70 KB for Montserrat. Confirm the TTF sizes before bundling.
- **Dark tokens are ours.** The design system supplies none. The values in section 6.5 are proposals subject to contrast testing.
- **Mockups are light only.** Any dark-mode decision here is new design, not design implementation.
- **Toolbar scope.** The formatting toolbar is the only place this PRD writes new interaction behaviour. If it grows into WYSIWYG, it needs its own spec.

## 14. Open questions

- Do tag pills use each tag's color, or the single `primary-soft` treatment the Tasks mockup shows? The mockup and the color palette feature disagree.
- Is a due time required, or optional with no time shown in the list?
- Should On-Time Rate count a task completed early as on time? This PRD says yes.
- Does `Completed by Tag` collapse the tail into `Other`, or stop at four rows?
- Manage Tags appears as a sheet. Confirm it is not a routed screen.

## 15. Done

- All seven screens match their mockups at a mobile viewport and stay usable at 320 wide and on a 1024 desktop window. The mockups set an 884px minimum height.
- Light and dark pass the contrast test.
- Every screen works with zero tags, one tag, and tags deleted mid-session.
- `flutter analyze` reports no errors and `flutter test` passes.
- The Markdown renderer draws every construct in section 9 with no unstyled fallback.

## 16. References

- [Design system](meta_tasks_design_system.md)
- Mockups in this folder: `tasks/code.html`, `new_task/code.html`, `notes/code.html`, `note_editor/code.html`, `logs/code.html`, `stats/code.html`, `manage_tags/code.html`
- [PLAN.md](../../PLAN.md) for the data, streak, and stats rules this PRD must keep
- [tickets/004-markdown-rendering.md](../../tickets/004-markdown-rendering.md)
