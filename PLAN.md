# Planner — Productivity Planner App

## 1. Overview

A cross-platform Flutter mobile app that helps users boost productivity by
planning tasks, logging daily activity, maintaining streaks, and reviewing
progress through stats.

Current state: the UI shell is built (screens, theming, routing, shared
widgets), but it runs on in-memory sample data. Streaks and stats are
hardcoded placeholders, and the persistence layer is missing. This plan
defines the work to turn the shell into a working MVP.

## 2. Goals

- Let users create, edit, complete, and delete daily tasks.
- Record an independent log of completed activities, including quick ad-hoc
  logs.
- Encourage consistency with correct streak tracking.
- Provide meaningful stats and progress visualizations derived from real data.
- Keep data local-first, private, and fast.

## 3. Non-Goals (MVP)

- Cloud sync or multi-device accounts.
- Social features, sharing, or leaderboards.
- Push notifications / reminders.
- Calendar integration.
- Tracked durations on log entries (schema reserves the column, UI deferred).

## 4. Tech Stack

- **Framework:** Flutter (stable channel), Dart SDK ^3.13.0.
- **State management:** Riverpod.
- **Local persistence:** SQLite via `sqflite` + `path`.
- **Charts/stats UI:** `fl_chart`.
- **Routing:** `go_router`.
- **Dates:** `intl`.
- **Code quality:** `flutter_lints`.
- **Testing:** `flutter_test`, `sqflite_common_ffi`.

## 5. Architecture

Feature-first structure under `lib/`:

```
lib/
  main.dart
  app.dart
  core/
    theme/
    router/
    database/
    utils/
  features/
    planner/
      application/
      data/
      domain/
      presentation/
    log/
      application/
      data/
      domain/
      presentation/
    stats/
      application/
      data/
      domain/
      presentation/
  shared/
    widgets/
```

Data flow: `UI -> Controller/Notifier -> Repository -> Database`.

State uses `AsyncNotifier` providers with explicit mutations. A shared
`databaseProvider` exposes the SQLite database; feature repositories wrap it.
Each feature exposes its own provider (`planner`, `log`, `streak`, `stats`),
so mutations deliberately invalidate or update only the providers they touch.

## 6. Data Model

### Task (`tasks`)

| Field | Type | Notes |
| --- | --- | --- |
| id | int | Auto-increment PK |
| title | String | Required |
| notes | String | Default empty |
| dueDate | DateTime? | Nullable, day granularity |
| isCompleted | bool | Default false |
| completedAt | DateTime? | Set when completed |
| createdAt | DateTime | Default now |
| updatedAt | DateTime | Default now |

`isOverdue` is **derived**, never stored: `dueDate < today && !isCompleted`.

### LogEntry (`log_entries`)

One independent row per completed activity occurrence.

| Field | Type | Notes |
| --- | --- | --- |
| id | int | Auto-increment PK |
| taskId | int? | FK to task, nullable for quick log |
| title | String | Snapshot of activity title |
| completedAt | DateTime | Timestamp of completion |
| durationMinutes | int? | Reserved, no UI yet |
| notes | String? | Snapshot of task notes on completion, or quick-log notes |

Deleting a task does **not** delete its historical log entries. Completing a
task inserts a log entry; reopening a task deletes its associated log entry.

### Streak

Derived from `log_entries`, never stored.

| Field | Type | Notes |
| --- | --- | --- |
| currentStreak | int | Consecutive days with >= 1 log, grace until today ends |
| longestStreak | int | Historical best consecutive-day run |
| lastActiveDate | DateTime? | Most recent day with a log |

Streak grace rule: the streak stays alive if the most recent activity was
today or yesterday. A skipped full day breaks it.

## 7. Features

### 7.1 Planner (Task Management)

**User stories**

- Create a task with a title, optional notes, and optional due date.
- Mark a task complete so it contributes to the log and streak.
- Reopen a completed task, removing its log entry.
- Edit and delete tasks.
- See tasks grouped as Overdue, Today, Upcoming, and Completed.

**Planner grouping**

- **Overdue:** `dueDate < today && !isCompleted`.
- **Today:** due today or no due date, not completed.
- **Upcoming:** `dueDate > today`, not completed.
- **Completed:** completed today only.

Ordering is deterministic:

- Overdue: due date ascending (oldest first).
- Today/Upcoming: due date then `createdAt`.
- Completed: `completedAt` descending.

**Acceptance criteria**

- Creating a task persists it and shows it in the correct section.
- Marking complete records a `LogEntry` transactionally.
- Editing and deleting update the UI immediately.
- Empty states explain what to do next.

**Edge cases**

- Very long titles truncate with a readable ellipsis.
- Deleting a completed task keeps its historical log entry.
- Reopening a task removes the log entry created by its completion.
- Editing an overdue task must not crash the date picker.

### 7.2 Logging (Activity History)

**User stories**

- See a chronological list of completed activities grouped by day.
- Filter logs by Today, This Week, This Month, or All.
- Log a quick ad-hoc activity without creating a task.
- Delete a log entry if a mistake was made.

**Log filters**

- Calendar-based ranges: this week is Monday–Sunday; this month is the current
  calendar month.

**Quick log**

- Presented as a bottom sheet with a title and optional notes.
- Completion timestamp is the current time.
- `durationMinutes` is not editable in this milestone.

**Acceptance criteria**

- Every task completion creates a log entry.
- Log entries display title, date/time, and optional notes.
- Quick log creates an entry with a nullable `taskId`.
- Deleting a log entry recalculates streak and stats correctly.

**Edge cases**

- Deleting a log entry does not delete or reopen the source task.
- Timezone/date boundaries use the user's local calendar day.

### 7.3 Streaks (Consistency)

**User stories**

- See the current streak.
- See the longest streak.
- A day counts toward the streak when at least one activity is logged.

**Acceptance criteria**

- Current streak increments on a new consecutive day.
- Current streak resets after a skipped full day.
- Streak display updates immediately after logging or deleting.

**Edge cases**

- Multiple logs on the same day count as one streak day.
- Logging after midnight local time starts a new day.
- A gap of exactly one skipped day breaks the streak.
- Today with no activity yet does not break the streak.

### 7.4 Stats (Progress Analytics)

**User stories**

- See total completed activities (all-time).
- See completion rate (all-time).
- See activity per day over a week or month.
- See average per day and most productive day for the selected range.

**Stats definitions**

- **Completed:** all-time count.
- **Completion rate:** all-time, `completed tasks ÷ total tasks created`.
- **Avg / day:** completions in selected range ÷ days in range.
- **Best day:** weekday with the most completions in the selected range.
- **Chart:** bar chart for week, line chart for month.

Ranges are calendar-based (current week and current month).

**Acceptance criteria**

- Stats page renders a chart for the selected range.
- Summary cards show real, derived values.
- Changing range updates the chart and range-scoped aggregates.

**Edge cases**

- Empty history shows a friendly empty state.
- Aggregate values are computed from logs, never stored.

## 8. Screens & Navigation

| Route | Screen | Purpose |
| --- | --- | --- |
| `/planner` | Planner | Today's tasks and quick actions |
| `/log` | Log | Chronological activity history with filters |
| `/stats` | Stats | Charts and summary analytics |
| `/task/new` | Task Form | Create task |
| `/task/:id/edit` | Task Form | Edit task |

Bottom navigation: Planner, Log, Stats.

## 9. Persistence Strategy

- Single SQLite database with `tasks` and `log_entries` tables.
- Schema versioned from day one (`version: 1`) with `onCreate`/`onUpgrade`
  migrations in `core/database/`.
- SQLite assigns auto-increment primary keys.
- Repositories abstract database access; UI never touches SQL directly.
- No seed data on first run.

## 10. State Management Strategy

- `AsyncNotifier` providers with explicit mutations.
- Shared `databaseProvider`; feature repositories wrap it.
- Providers: `plannerProvider`, `logProvider`, `streakProvider`,
  `statsProvider`.
- `completeTask` and `reopenTask` run their multi-table writes in a single
  SQLite transaction.
- Database is injected through `ProviderScope` overrides, keeping `main()`
  trivial and enabling in-memory test databases.

## 11. Date Handling

All calendar-day math is centralized in `core/utils/date_utils.dart` with
pure helpers for `startOfDay`, `addDays`, `daysBetween`, and `isSameDay`.
Helpers use calendar arithmetic (constructing new `DateTime` values), never
`Duration`-based day math, to stay DST-safe.

## 12. Known Bugs to Fix

- **Date picker crash:** editing an overdue task passes an `initialDate`
  before `firstDate`; allow past dates when editing, but keep new-task
  validation "today or later".
- **Dark-mode semantic colors:** `overdue`, `upcoming`, `streakActive`, and
  chart colors are read as static light consts, so they don't switch in dark
  mode. Resolve them via a `ThemeExtension` (`AppPalette`) instead.

## 13. Testing Strategy

- Unit tests for streak calculation.
- Unit tests for stats aggregates.
- Unit tests for planner grouping and ordering.
- Unit tests for date utilities.
- Repository tests using `sqflite_common_ffi`.
- Widget tests for task creation, completion, quick log, and stats rendering,
  using injected in-memory databases.

## 14. Milestones

1. **Database & repositories** — schema, migrations, task/log repositories.
2. **Domain services** — streak, stats aggregates, planner grouping, date
   utilities.
3. **State layer** — `AsyncNotifier` providers and transactional mutations.
4. **Wire the UI** — connect Planner, Log, and Stats to real providers.
5. **Quick log** — bottom-sheet quick log and log deletion semantics.
6. **Bugs & polish** — dark-mode palette extension, date-picker fix, empty
   states, accessibility.
7. **Tests & QA** — full targeted test suite; `flutter analyze` and
   `flutter test` pass.

## 15. Definition of Done (MVP)

- Users can create, edit, complete, reopen, and delete tasks.
- Every completion is recorded in an independent log entry.
- Quick log works without a source task.
- Current and longest streaks calculate correctly across date boundaries.
- Stats show all-time totals/rate and range-scoped per-day aggregates.
- All critical logic has passing tests.
- `flutter analyze` and `flutter test` pass.
