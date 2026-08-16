# Planner — Productivity Planner App

## 1. Overview

A cross-platform Flutter mobile app that helps users boost productivity by
planning tasks, logging daily activity, maintaining streaks, and reviewing
progress through stats.

Current state: the repository is a fresh Flutter scaffold (counter demo). This
plan defines the roadmap from scaffold to a production-ready MVP.

## 2. Goals

- Let users create and complete daily tasks/activities.
- Record a log of completed activities over time.
- Encourage consistency with streak tracking.
- Provide meaningful stats and progress visualizations.
- Keep data local-first, private, and fast.

## 3. Non-Goals (MVP)

- Cloud sync or multi-device accounts.
- Social features, sharing, or leaderboards.
- Push notifications / reminders (can be a later milestone).
- Calendar integration.

## 4. Tech Stack

- **Framework:** Flutter (stable channel), Dart SDK ^3.13.0
- **State management:** Riverpod (or Provider as fallback)
- **Local persistence:** SQLite via `sqflite` + `path` (relational data with
  dates and aggregates) or `drift` for type-safe queries
- **Charts/stats UI:** `fl_chart`
- **Routing:** `go_router`
- **Dates:** `intl`
- **Code quality:** `flutter_lints` (already configured)
- **Testing:** `flutter_test`, `sqflite_common_ffi` for repository unit tests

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
      data/
      domain/
      presentation/
    log/
      data/
      domain/
      presentation/
    stats/
      data/
      domain/
      presentation/
  shared/
    models/
    widgets/
```

Data flow: `UI -> Controller/Notifier -> Repository -> Database`.

## 6. Data Model

### Task

| Field | Type | Notes |
| --- | --- | --- |
| id | int | Auto-increment PK |
| title | String | Required |
| notes | String? | Optional |
| dueDate | DateTime? | Nullable, day granularity |
| isCompleted | bool | Default false |
| completedAt | DateTime? | Set when completed |
| createdAt | DateTime | Default now |
| updatedAt | DateTime | Default now |

### LogEntry

One row per completed activity occurrence.

| Field | Type | Notes |
| --- | --- | --- |
| id | int | Auto-increment PK |
| taskId | int | FK to Task, nullable for ad-hoc log |
| title | String | Snapshot of task title at completion |
| completedAt | DateTime | Timestamp of completion |
| durationMinutes | int? | Optional tracked duration |
| notes | String? | Optional completion note |

### Streak

Derived from LogEntry, not stored as mutable state.

| Field | Type | Notes |
| --- | --- | --- |
| currentStreak | int | Consecutive days with >= 1 log up to today/yesterday |
| longestStreak | int | Historical best consecutive-day run |
| lastActiveDate | DateTime? | Most recent day with a log |

## 7. Features

### 7.1 Planner (Task Management)

**User stories**

- As a user, I can create a task with a title so I can plan work.
- As a user, I can mark a task complete so it contributes to my log and streak.
- As a user, I can edit a task so I can correct or update details.
- As a user, I can delete a task so my list stays relevant.
- As a user, I can see overdue, today, and upcoming tasks separately.

**Acceptance criteria**

- Creating a task persists it and shows it in the task list.
- Marking complete records a `LogEntry` with the completion timestamp.
- Editing and deleting update the UI immediately.
- Empty states explain what to do next.

**Edge cases**

- Very long titles are truncated with a readable ellipsis.
- Deleting a completed task does not delete its historical log entry.
- Completing the same task twice should be prevented or clearly handled.

### 7.2 Logging (Activity History)

**User stories**

- As a user, I can see a chronological list of completed activities.
- As a user, I can filter logs by date so I can review a specific day.
- As a user, I can log a quick ad-hoc activity without creating a task.
- As a user, I can delete a log entry if I made a mistake.

**Acceptance criteria**

- Every task completion creates a log entry.
- Log entries display title, date/time, and optional duration.
- Deleting a log entry recalculates streak and stats correctly.

**Edge cases**

- Deleting a log entry should not delete the source task.
- Timezone/date boundaries use the user's local calendar day.

### 7.3 Streaks (Consistency)

**User stories**

- As a user, I can see my current streak so I stay motivated.
- As a user, I can see my longest streak so I understand my best run.
- As a user, a day counts toward my streak when I log at least one activity.

**Acceptance criteria**

- Current streak increments when I log activity on a new consecutive day.
- Current streak resets when a calendar day is skipped.
- Streak display updates immediately after logging.

**Edge cases**

- Multiple logs on the same day count as one streak day.
- Logging after midnight local time starts a new day.
- A gap of exactly one skipped day breaks the streak.

### 7.4 Stats (Progress Analytics)

**User stories**

- As a user, I can see total completed activities.
- As a user, I can see activity per day over a week or month.
- As a user, I can see completion rate for planned tasks.
- As a user, I can see my most productive days and average daily completions.

**Acceptance criteria**

- Stats page renders a bar/line chart for a selected range.
- Summary cards show total completions, current streak, and completion rate.
- Selecting a different date range updates the chart and aggregates.

**Edge cases**

- Empty history shows a friendly empty state, not a broken chart.
- Aggregate values are computed from logs, never stored (no drift).

## 8. Screens & Navigation

| Route | Screen | Purpose |
| --- | --- | --- |
| `/` | Home / Planner | Today's tasks and quick actions |
| `/log` | Log | Chronological activity history with filters |
| `/stats` | Stats | Charts and summary analytics |
| `/task/new` | Task Form | Create task |
| `/task/:id/edit` | Task Form | Edit task |

Bottom navigation: Planner, Log, Stats.

## 9. Persistence Strategy

- Use a single SQLite database with tables `tasks` and `log_entries`.
- Version the schema with migrations from day one.
- Repositories abstract database access; UI never touches SQL directly.
- Keep `database.dart` and migrations in `core/database/`.

## 10. State Management Strategy

- Riverpod providers for:
  - task list (filtered by today/overdue/upcoming)
  - log list (filtered by date range)
  - streak value
  - stats aggregates
- Prefer immutable models and computed/derived state for streak and stats.

## 11. Testing Strategy

- Unit tests for streak calculation (most critical logic).
- Unit tests for stats aggregates.
- Repository tests using `sqflite_common_ffi`.
- Widget tests for task creation, completion, and stats rendering.
- Golden tests optional; keep visual snapshots minimal.

## 12. Milestones

1. **Foundation** — project structure, theme, routing, database setup, migrations.
2. **Planner MVP** — task CRUD and completion flow.
3. **Logging** — activity history, ad-hoc logging, date filters.
4. **Streaks** — streak calculation and display.
5. **Stats** — charts, aggregates, date ranges.
6. **Polish & QA** — empty states, accessibility, tests, edge-case hardening.

## 13. Risks & Mitigations

| Risk | Mitigation |
| --- | --- |
| Date/timezone bugs break streaks | Centralize date handling; use local calendar days; write thorough tests |
| Schema changes become painful | Use migrations from the start |
| Scope creep (sync, notifications) | Explicit non-goals; revisit after MVP |
| Overly complex stats UI | Start with simple cards + one chart |

## 14. Definition of Done (MVP)

- Users can create, edit, complete, and delete tasks.
- Every completion is recorded in the log.
- Current and longest streaks calculate correctly across date boundaries.
- Stats show total completions, completion rate, and activity chart.
- All critical logic has passing tests.
- `flutter analyze` and `flutter test` pass.
