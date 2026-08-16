# Planner — App Design

## 1. Design Principles

- **Calm and focused:** the app reduces friction so users can plan and log
  quickly. Visual noise is minimized.
- **Progress-forward:** streaks and stats are celebrated through color and
  motion, not hidden in menus.
- **Accessible:** sufficient contrast, large touch targets (minimum 48x48dp),
  and support for light and dark themes.
- **Consistent:** shared components for cards, chips, empty states, and forms.

## 2. Color Theme

The palette uses a calm indigo primary with warm amber accents for progress and
streaks. Semantic colors stay consistent across light and dark modes.

### 2.1 Brand Palette

| Token | Light | Dark | Usage |
| --- | --- | --- | --- |
| `primary` | `#5B5FEF` | `#8C8FF7` | App bar, primary buttons, active nav |
| `onPrimary` | `#FFFFFF` | `#1C1B2E` | Text/icons on primary |
| `secondary` | `#FFB347` | `#FFC46B` | Streak flame, highlights |
| `onSecondary` | `#3A2A00` | `#3A2A00` | Text/icons on secondary |
| `background` | `#F7F7FC` | `#12121A` | Screen background |
| `surface` | `#FFFFFF` | `#1E1E28` | Cards, sheets, app bar surface |
| `error` | `#D64545` | `#FF7B7B` | Destructive actions, overdue labels |
| `success` | `#2E9E5B` | `#58C785` | Completed state |
| `outline` | `#E3E3EE` | `#2E2E3C` | Dividers, card borders |

### 2.2 Extended Semantic Colors

| Token | Light | Dark | Usage |
| --- | --- | --- | --- |
| `overdue` | `#D64545` | `#FF7B7B` | Overdue task labels |
| `today` | `#5B5FEF` | `#8C8FF7` | Today section header |
| `upcoming` | `#6B7280` | `#9CA3AF` | Upcoming task labels |
| `chartPrimary` | `#5B5FEF` | `#8C8FF7` | Bar/line series |
| `chartSecondary` | `#FFB347` | `#FFC46B` | Secondary series |
| `streakActive` | `#FF8A3D` | `#FFA15C` | Active streak flame |

## 3. Typography

Use the Material default type scale with consistent weights and sizes.

| Role | Size | Weight | Notes |
| --- | --- | --- | --- |
| Display / big number | 40 | Bold | Streak count, hero stats |
| Screen title | 24 | Semi-bold | App bar or page header |
| Section header | 16 | Semi-bold | "Today", "Overdue" |
| Body | 16 | Regular | Task titles, list items |
| Secondary text | 14 | Regular | Dates, notes, metadata |
| Caption | 12 | Regular | Chart labels, helper text |

Guidelines:

- Task titles use 16sp regular; completed tasks use strikethrough and reduced
  opacity.
- Numbers in stats use tabular figures (`FontFeature.tabularFigures`) to avoid
  width shifting.

## 4. Spacing & Layout

Base spacing unit: **4dp**.

| Token | Value |
| --- | --- |
| `xs` | 4 |
| `sm` | 8 |
| `md` | 16 |
| `lg` | 24 |
| `xl` | 32 |

- Screen horizontal padding: 16dp.
- Card padding: 16dp.
- Gap between list items: 8dp.
- Gap between sections: 24dp.
- Minimum tap target: 48x48dp.
- Rounded corners: cards 16dp, chips 12dp, buttons 12dp.

## 5. Shared Components

### 5.1 TaskTile

- Left: completion checkbox (rounded square, success color when checked).
- Center: title + optional due date/notes.
- Right: overflow menu (edit, delete).
- Overdue tasks show an `overdue` label.
- Completed tasks are dimmed with strikethrough.
- Swipe actions: complete (right), delete (left).

### 5.2 StatCard

- Card with a label, large value, optional delta/trend icon.
- Used for total completions, current streak, completion rate.

### 5.3 EmptyState

- Centered illustration/icon, short headline, supporting text, optional CTA.
- Used when there are no tasks, no logs, or no stats.

### 5.4 StreakBadge

- Flame icon + count, amber when active, gray when inactive.
- Shows tooltip/label "N day streak".

### 5.5 BottomNavBar

- Three tabs: Planner, Log, Stats.
- Active tab uses `primary`; inactive uses muted outline color.
- Uses Material 3 `NavigationBar`.

## 6. Screen Designs

### 6.1 Planner / Home (`/`)

**Purpose:** today's focus and quick task management.

Layout (top to bottom):

1. **App bar**
   - Greeting/date header (e.g., "Today, Aug 16").
   - Streak badge on the right.
2. **Quick summary strip**
   - Compact horizontal row: tasks due today, completed count.
3. **Sections (scrollable)**
   - **Overdue** — red section header, collapsible.
   - **Today** — primary section header.
   - **Upcoming** — muted section header.
4. **Floating action button (+)** opens the new-task form.

Interactions:

- Tap checkbox to complete a task.
- Tap a task to edit.
- Long-press or overflow menu to delete.

### 6.2 New/Edit Task Form (`/task/new`, `/task/:id/edit`)

**Purpose:** create or update a task.

Fields:

- Title (required, single line).
- Notes (optional, multi-line).
- Due date (optional, date picker).
- Save/Cancel actions in the app bar or bottom sheet.

Validation:

- Title cannot be blank.
- Due date can be today or later for new tasks.

### 6.3 Log (`/log`)

**Purpose:** chronological history of completed activity.

Layout:

1. **App bar** — title "Log" + date filter chip.
2. **Filter chips** — Today, This Week, This Month, All.
3. **Log list (grouped by day)**
   - Day header (e.g., "Wednesday, Aug 15").
   - Entries show title, completion time, optional duration.
4. **Quick log button** — logs an ad-hoc activity without a task.

Interactions:

- Swipe or overflow to delete a log entry.
- Deleting recalculates streak and stats.

### 6.4 Stats (`/stats`)

**Purpose:** visualize progress and consistency.

Layout:

1. **App bar** — title "Stats" + range selector (Week/Month).
2. **Hero streak card**
   - Large current streak number + flame.
   - Longest streak as secondary text.
3. **Summary grid (2 columns)**
   - Total completions.
   - Completion rate.
   - Average per day.
   - Most productive day.
4. **Activity chart**
   - Bar chart (week) or line chart (month).
   - X axis: dates; Y axis: completions.
   - Empty state if no data in range.

## 7. Motion & Feedback

- Checkbox completion animates with a short scale/opacity transition.
- Streak flame pulses subtly when it increments.
- Screen transitions use default Material page transitions.
- Charts animate on first load (`fl_chart` swap/duration).
- Haptic feedback on task completion (light impact).

## 8. Dark Mode

- All tokens are defined for both light and dark (see palette).
- Follow system theme by default with optional manual toggle later.
- Avoid pure black backgrounds; use `#12121A` for reduced eye strain.
- Maintain WCAG AA contrast (4.5:1 for normal text).

## 9. Accessibility

- All interactive elements have `Semantics` labels or tooltips.
- Text scales with system font size settings.
- Color is never the only indicator (use icons/labels alongside).
- Overdue/completed states include text labels, not just color.
- Charts provide textual summaries for screen readers.

## 10. Implementation Notes

- Define colors in `core/theme/app_colors.dart` as static consts or a
  `ColorScheme` extension.
- Build `ThemeData` in `core/theme/app_theme.dart` with light/dark variants.
- Reuse spacing and corner radius constants in `core/theme/app_dimens.dart`.
- Keep widgets in `shared/widgets/` for cross-feature reuse.
- Chart styling centralized in `stats/presentation/widgets/activity_chart.dart`.
