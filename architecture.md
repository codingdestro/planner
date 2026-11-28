# Planner — Application Architecture

> **Scope:** Ground-truth architectural specification derived directly from the codebase (`lib/`, `test/`, `pubspec.yaml`, and `tickets/`), paired with module-design analysis (`codebase-design` and `domain-modeling` principles) to guide rebuilding or updating the application.
>
> **Verification baseline:** `flutter analyze` (0 issues) and `flutter test` (40/40 tests passing) at time of writing.

---

## 1. System Overview & Tech Stack

**Planner** is a local-first, offline-only Flutter productivity app combining four capabilities:
1. **Planner** — Task management with Overdue / Today / Upcoming / Completed-today sections.
2. **Notes** — Markdown notes with separate Reading (rendered) and Writing (source) modes and unsaved-change guards.
3. **Log** — Chronological activity history fed by task completions and ad-hoc quick logs.
4. **Stats** — Streak tracking, all-time summary metrics, and range-scoped charts.

### Dependencies (`pubspec.yaml`)

| Concern | Package | Version | Notes |
| --- | --- | --- | --- |
| SDK | Flutter / Dart | Dart `^3.13.0` | Material 3 (`useMaterial3: true`) |
| State & DI | `flutter_riverpod` | `^3.4.2` | `FutureProvider`, `AsyncNotifierProvider`, `.family`, `ProviderScope` overrides |
| Navigation | `go_router` | `^17.5.0` | `StatefulShellRoute.indexedStack` + top-level push routes |
| Persistence | `sqflite` | `^2.4.3` | Local SQLite (`planner.db`, schema v2) |
| Desktop / Test SQLite | `sqflite_common_ffi` | `^2.4.2` | Linux/Windows runtime + in-memory unit/widget tests |
| Path utilities | `path` | `^1.9.1` | Database path construction |
| Charts | `fl_chart` | `^1.2.0` | `BarChart` (week) and `LineChart` (month) |
| Formatting | `intl` | `^0.20.3` | Date/time formatting (`DateFormat`) |
| Markdown | `flutter_markdown_plus` | `^1.0.12` | `MarkdownBody` in note Reading mode |
| External links | `url_launcher` | `^6.3.3` | Opens `http`, `https`, `mailto` links from notes |
| Lints | `flutter_lints` | `^6.0.0` | Configured in `analysis_options.yaml` |

### Target Platforms
- **Supported at runtime:** Android, iOS, macOS (via `sqflite` default `databaseFactory`), Linux, and Windows (via `sqflite_common_ffi`).
- **Not currently supported:** Flutter Web. Although `web/` scaffolding exists, `lib/core/database/database_factory_io.dart` directly imports `dart:io` (`Platform`), which prevents web compilation without conditional imports and a web-compatible storage adapter.

---

## 2. High-Level Architecture

The codebase follows a **feature-first layered architecture** under `lib/`:
- `core/` — Cross-cutting infrastructure (database, router, theme, date utilities).
- `features/<feature>/` — Vertical slices organized into `domain/`, `data/`, `application/`, and `presentation/`.
- `shared/widgets/` — Reusable UI tiles and indicators shared across features.

```mermaid
flowchart TD
  subgraph Presentation["Presentation Layer (Widgets & Screens)"]
    App["PlannerApp (app.dart)"]
    Router["AppRouter (StatefulShellRoute)"]
    PlannerUI["PlannerScreen + TaskFormScreen"]
    NotesUI["NotesScreen + NoteDetailScreen + NoteEditorScreen"]
    LogUI["LogScreen + QuickLogSheet"]
    StatsUI["StatsScreen"]
  end

  subgraph Application["Application Layer (Riverpod Notifiers)"]
    PlannerP["plannerProvider (PlannerNotifier)"]
    NotesP["notesProvider (NotesNotifier)"]
    LogP["logProvider (LogNotifier)"]
    StreakP["streakProvider (StreakNotifier)"]
    StatsP["statsProvider(StatsRange) (StatsNotifier)"]
  end

  subgraph Domain["Domain Layer (Entities & Pure Logic)"]
    TaskD["Task + PlannerGrouping"]
    NoteD["Note"]
    LogD["LogEntry + Streak + StreakCalculator"]
    StatsD["StatsAggregate + StatsCalculator"]
    DateU["AppDateUtils"]
  end

  subgraph Data["Data Layer (Repositories & SQLite)"]
    PlannerRepo["PlannerRepository"]
    TaskRepo["TaskRepository"]
    LogRepo["LogRepository"]
    NoteRepo["NoteRepository"]
    DB["AppDatabase (SQLite v2: tasks, log_entries, notes)"]
  end

  App --> Router
  Router --> PlannerUI & NotesUI & LogUI & StatsUI

  PlannerUI --> PlannerP & StreakP
  NotesUI --> NotesP
  LogUI --> LogP
  StatsUI --> StatsP & StreakP

  PlannerP -->|invalidates on create/complete/reopen| LogP
  StatsP -->|watches| LogP & PlannerP

  PlannerP --> PlannerRepo
  NotesP --> NoteRepo
  LogP --> LogRepo
  StreakP --> LogRepo

  PlannerRepo --> TaskRepo
  PlannerRepo --> DB
  TaskRepo --> DB
  LogRepo --> DB
  NoteRepo --> DB

  PlannerP -.-> TaskD
  NotesP -.-> NoteD
  LogP -.-> LogD
  StreakP -.-> LogD
  StatsP -.-> StatsD
  TaskD & LogD & StatsD --> DateU
```

---

## 3. Directory & Module Map

### Entry & Core (`lib/`)

| Path | Symbol(s) | Responsibility |
| --- | --- | --- |
| `lib/main.dart` | `main()` | Calls `runApp(const PlannerApp())`. |
| `lib/app.dart` | `PlannerApp` | `StatefulWidget` owning a `GoRouter` instance; wraps `MaterialApp.router` in `ProviderScope(overrides: ...)` with light/dark `AppTheme` and `ThemeMode.system`. |
| `lib/core/database/app_database.dart` | `AppDatabase` | SQLite open helper, `schemaVersion = 2`, `PRAGMA foreign_keys = ON`, schema creation, and incremental `_migrate` loop. |
| `lib/core/database/database_factory_io.dart` | `resolveDatabaseFactory()` | Returns `databaseFactoryFfi` (initialized) on Linux/Windows; default `sqflite.databaseFactory` otherwise. |
| `lib/core/database/database_provider.dart` | `databaseProvider` | `FutureProvider<Database>` opening `AppDatabase`. Primary DI seam for tests. |
| `lib/core/database/repository_providers.dart` | `taskRepositoryProvider`, `logRepositoryProvider`, `plannerRepositoryProvider`, `noteRepositoryProvider` | `FutureProvider` wrappers injecting `databaseProvider.future`. |
| `lib/core/router/app_router.dart` | `AppRouter`, `_AppShell` | `GoRouter` config with 4-tab `StatefulShellRoute.indexedStack` and 3 top-level form/editor routes. |
| `lib/core/theme/app_colors.dart` | `AppColors` | Static light & dark hex constants. |
| `lib/core/theme/app_dimens.dart` | `AppDimens` | Spacing (`xs=4`..`xl=32`), paddings (`16`), gaps (`8`, `24`), tap target (`48`), radii (`16`, `12`). |
| `lib/core/theme/app_palette.dart` | `AppPalette` | `ThemeExtension<AppPalette>` resolving semantic colors (`overdue`, `today`, `upcoming`, `chartPrimary`, `chartSecondary`, `streakActive`, `success`). |
| `lib/core/theme/app_theme.dart` | `AppTheme` | Builds light and dark Material 3 `ThemeData` with `AppPalette` extension and widget themes. |
| `lib/core/utils/app_date_utils.dart` | `AppDateUtils` | Pure, DST-safe calendar-day arithmetic (`startOfDay`, `addDays`, `isSameDay`, `daysBetween`, `startOfWeek`, `startOfMonth`, `daysInMonth`). |

### Features & Shared Widgets

| Feature | Layer | Files & Key Symbols |
| --- | --- | --- |
| **Planner** | `domain` | `task.dart` (`Task`), `planner_grouping.dart` (`PlannerSections`, `PlannerGrouping`) |
| | `data` | `task_repository.dart` (`TaskRepository`), `planner_repository.dart` (`PlannerRepository`) |
| | `application` | `planner_provider.dart` (`plannerProvider`, `PlannerNotifier`) |
| | `presentation` | `planner_screen.dart` (`PlannerScreen`), `task_form_screen.dart` (`TaskFormScreen`, `TaskFormArgs`, `TaskFormResult`) |
| **Notes** | `domain` | `note.dart` (`Note`) |
| | `data` | `note_repository.dart` (`NoteRepository`) |
| | `application` | `notes_provider.dart` (`notesProvider`, `NotesNotifier`) |
| | `presentation` | `notes_screen.dart` (`NotesScreen`, `NoteDetailScreen`), `note_editor_screen.dart` (`NoteEditorScreen`) |
| **Log** | `domain` | `log_entry.dart` (`LogEntry`), `streak.dart` (`Streak`, `StreakCalculator`) |
| | `data` | `log_repository.dart` (`LogRepository`) |
| | `application` | `log_provider.dart` (`logProvider`, `LogNotifier`), `streak_provider.dart` (`streakProvider`, `StreakNotifier`) |
| | `presentation` | `log_screen.dart` (`LogScreen`, `LogFilter`, `QuickLogSheet`, `QuickLogResult`) |
| **Stats** | `domain` | `stats.dart` (`DailyActivity`, `StatsAggregate`), `stats_range.dart` (`StatsRange`), `stats_calculator.dart` (`StatsCalculator`) |
| | `application` | `stats_provider.dart` (`statsProvider`, `StatsNotifier`) |
| | `presentation` | `stats_screen.dart` (`StatsScreen`) |
| **Shared** | `widgets` | `task_tile.dart` (`TaskTile`), `log_entry_tile.dart` (`LogEntryTile`), `streak_badge.dart` (`StreakBadge`) |

---

## 4. Domain Model & Business Invariants

### Entities

1. **`Task`** (`lib/features/planner/domain/task.dart`)
   - Fields: `id` (`int`), `title` (`String`), `notes` (`String`, default `''`), `dueDate` (`DateTime?`, day granularity), `isCompleted` (`bool`), `completedAt` (`DateTime?`), `createdAt` (`DateTime`), `updatedAt` (`DateTime`).
   - Derived behavior: `isOverdueOn(DateTime today)` returns `true` iff `dueDate != null && !isCompleted && daysBetween(startOfDay(dueDate), today) > 0`.
2. **`LogEntry`** (`lib/features/log/domain/log_entry.dart`)
   - Fields: `id` (`int`), `taskId` (`int?`), `title` (`String`), `completedAt` (`DateTime`), `durationMinutes` (`int?`, reserved in schema, no UI), `notes` (`String?`).
   - Represents an immutable historical completion snapshot (either linked to a `Task` or created via Quick Log with `taskId == null`).
3. **`Note`** (`lib/features/notes/domain/note.dart`)
   - Fields: `id` (`int`), `body` (`String`, Markdown source), `createdAt` (`DateTime`), `updatedAt` (`DateTime`).
4. **Derived Domain Aggregates (Never Persisted)**
   - **`PlannerSections`** (`planner_grouping.dart`):
     - `overdue`: `!isCompleted && isOverdueOn(today)`, sorted by `dueDate` ascending.
     - `today`: `!isCompleted && (dueDate == null || isSameDay(dueDate, today))`, sorted by `dueDate` asc (nulls first via `_compareNullable`) then `createdAt` asc.
     - `upcoming`: `!isCompleted && dueDate > today`, sorted by `dueDate` asc then `createdAt` asc.
     - `completed`: `isCompleted && completedAt != null && isSameDay(completedAt, today)`, sorted by `completedAt` descending.
   - **`Streak`** (`streak.dart`):
     - `currentStreak`, `longestStreak`, `lastActiveDate`.
     - Computed from distinct calendar days (`AppDateUtils.startOfDay(entry.completedAt)`). Multiple entries on one day count as 1 day. `currentStreak` stays alive if `lastActiveDate` is today or yesterday (grace until today ends); any full skipped day resets `currentStreak` to `0`.
   - **`StatsAggregate`** (`stats.dart`, `stats_calculator.dart`):
     - `totalCompletions`: all-time `logs.length`.
     - `completionRate`: `tasks.isEmpty ? 0.0 : logs.length / tasks.length` (note: includes quick logs in numerator because it uses `logs.length`, so rate can exceed `1.0` if quick logs exist).
     - `averagePerDay`: completions within `[rangeStart, rangeStart + days)` divided by `days`.
     - `mostProductiveDay`: `DateTime?` in the selected range with highest completion count (`null` if 0 completions in range).
     - `dailyActivity`: zero-filled `List<DailyActivity>` of length `days`.

### Cross-Entity Invariants
- **Completing a task (`PlannerRepository.completeTask`)**: Runs in a single SQLite transaction. Idempotent (no-op if task missing or already completed). Inserts a snapshot row into `log_entries` (`title`, `completed_at`, `notes: task.notes.isEmpty ? null : task.notes`, `task_id`) and sets `tasks.is_completed = 1`, `completed_at`, `updated_at`.
- **Reopening a task (`PlannerRepository.reopenTask`)**: Runs in a single SQLite transaction. No-op if task missing or not completed. Finds the latest `log_entries` row matching `task_id` (`ORDER BY completed_at DESC LIMIT 1`), deletes that row, and resets `is_completed = 0`, `completed_at = NULL`.
- **Deleting a task (`TaskRepository.delete`)**: Preserves historical `log_entries`; SQLite `ON DELETE SET NULL` sets `log_entries.task_id = NULL` while retaining `title`, `notes`, and `completed_at`.
- **Deleting a log entry (`LogRepository.delete`)**: Deletes only the `log_entries` row; does **not** reopen or delete the source `Task`.
- **Date arithmetic (`AppDateUtils`)**: Uses calendar-component `DateTime(y, m, d)` and `DateTime.utc(...)` for `daysBetween` to avoid DST hour-drift bugs. `TaskRepository` normalizes `dueDate` to local midnight (`_dayOnly`) on write.

---

## 5. Persistence & Data Layer

### SQLite Schema (`AppDatabase`, `schemaVersion = 2`)

Foreign keys are enabled on open via `PRAGMA foreign_keys = ON`. All dates/timestamps are stored as `INTEGER` epoch milliseconds (`millisecondsSinceEpoch`).

```sql
-- Version 1
CREATE TABLE tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  notes TEXT NOT NULL DEFAULT '',
  due_date INTEGER,
  is_completed INTEGER NOT NULL DEFAULT 0,
  completed_at INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE log_entries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  task_id INTEGER,
  title TEXT NOT NULL,
  completed_at INTEGER NOT NULL,
  duration_minutes INTEGER,
  notes TEXT,
  FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE SET NULL
);

CREATE INDEX idx_tasks_due_date ON tasks (due_date);
CREATE INDEX idx_log_entries_completed_at ON log_entries (completed_at);

-- Version 2 (added via onUpgrade v1 -> v2 and onCreate)
CREATE TABLE notes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  body TEXT NOT NULL DEFAULT '',
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
```

### Repository Design
- `TaskRepository`, `LogRepository`, and `NoteRepository` accept `DatabaseExecutor` (the common supertype of `Database` and `Transaction` in `sqflite`). This lets `PlannerRepository` compose `TaskRepository(txn)` inside `_db.transaction((txn) async { ... })`.
- `PlannerRepository` accepts `Database` (needed to call `_db.transaction`) and delegates single-table task CRUD to `TaskRepository(_db)`, while handling cross-table `completeTask`/`reopenTask` transactions and also exposing `getLogEntries()`.

---

## 6. State Management & Reactive Flow (Riverpod)

### Provider Graph

| Provider | Type | Watches | Mutators |
| --- | --- | --- | --- |
| `databaseProvider` | `FutureProvider<Database>` | — | Read-only singleton |
| `taskRepositoryProvider` | `FutureProvider<TaskRepository>` | `databaseProvider.future` | *(Currently unused by notifiers)* |
| `logRepositoryProvider` | `FutureProvider<LogRepository>` | `databaseProvider.future` | — |
| `plannerRepositoryProvider` | `FutureProvider<PlannerRepository>` | `databaseProvider.future` | — |
| `noteRepositoryProvider` | `FutureProvider<NoteRepository>` | `databaseProvider.future` | — |
| `plannerProvider` | `AsyncNotifierProvider<PlannerNotifier, List<Task>>` | `plannerRepositoryProvider.future` | `createTask`, `updateTask`, `deleteTask`, `completeTask`, `reopenTask` |
| `logProvider` | `AsyncNotifierProvider<LogNotifier, List<LogEntry>>` | `logRepositoryProvider.future` | `createQuickLog`, `deleteEntry` |
| `streakProvider` | `AsyncNotifierProvider<StreakNotifier, Streak>` | `logRepositoryProvider.future` | *(Derived, no mutators)* |
| `statsProvider(StatsRange)` | `AsyncNotifierProvider.family<StatsNotifier, StatsAggregate, StatsRange>` | `logProvider.future`, `plannerProvider.future` | *(Derived, no mutators)* |
| `notesProvider` | `AsyncNotifierProvider<NotesNotifier, List<Note>>` | `noteRepositoryProvider.future` | `createNote`, `updateNote`, `deleteNote` |

### Mutation & Invalidation Behavior
- **Self-updates:** `PlannerNotifier`, `LogNotifier`, and `NotesNotifier` persist to SQLite, then re-query all rows and assign `state = AsyncData(...)`.
- **Cross-provider updates:**
  - `PlannerNotifier.createTask`, `completeTask`, `reopenTask` call `ref.invalidate(logProvider)`. (`createTask` does not affect logs, so its invalidation is redundant.)
  - `statsProvider` automatically rebuilds whenever `logProvider` or `plannerProvider` changes because it watches both `.future`s.
  - **Gap:** `streakProvider` watches `logRepositoryProvider.future` directly instead of `logProvider.future`, and neither `PlannerNotifier` nor `LogNotifier` invalidates `streakProvider`. As a result, **streaks do not refresh live** after completing/reopening tasks or creating/deleting log entries until the provider is otherwise disposed/rebuilt.

---

## 7. Navigation, Screens & Theming

### Routes (`AppRouter`)

| Path | Name | Screen | Presentation Context |
| --- | --- | --- | --- |
| `/planner` | `planner` | `PlannerScreen` | Tab 0 (`IndexedStack` branch 0) |
| `/notes` | `notes` | `NotesScreen` | Tab 1 (`IndexedStack` branch 1) |
| `/notes/:id` | `note-detail` | `NoteDetailScreen` | Child route under `/notes` (parses `id` param, watches `notesProvider`) |
| `/log` | `log` | `LogScreen` | Tab 2 (`IndexedStack` branch 2) |
| `/stats` | `stats` | `StatsScreen` | Tab 3 (`IndexedStack` branch 3) |
| `/task/new` | `task-new` | `TaskFormScreen` | Top-level push; pops `TaskFormResult` |
| `/task/:id/edit` | `task-edit` | `TaskFormScreen` | Top-level push; expects `state.extra as TaskFormArgs?`, pops `TaskFormResult` |
| `/note/new` | `note-new` | `NoteEditorScreen` | Top-level push; saves directly via `notesProvider.notifier.createNote` |

> **Navigation note:** Because `PlannerScreen` and `NotesScreen` both render a `FloatingActionButton` inside a `StatefulShellRoute.indexedStack`, `NotesScreen` sets `heroTag: 'notes-add-button'` to avoid Hero tag collisions.

### Screen Responsibilities
- **`PlannerScreen`**: Displays date subtitle, `StreakBadge` in app bar, and `PlannerGrouping` sections (`Overdue`, `Today`, `Upcoming`, `Completed`). Launches `TaskFormScreen` and persists returned `TaskFormResult` via `plannerProvider.notifier`.
- **`TaskFormScreen`**: Stateless relative to Riverpod — pure form returning `TaskFormResult` via `Navigator.pop`. Validates non-blank title. Date picker allows past dates (up to 365 days back) when editing an already-overdue task, and `today..+5y` otherwise.
- **`NotesScreen`**: Lists notes ordered by `updated_at DESC, id DESC`, derives list preview title from the first non-empty Markdown line (stripping `#` heading markers), and supports delete confirmation dialog.
- **`NoteDetailScreen`** *(located in `notes_screen.dart`)*: `SegmentedButton` toggles `_NoteMode.reading` (`MarkdownBody` with `selectable: true` and scheme-restricted `_openLink` for `http`/`https`/`mailto`) and `_NoteMode.writing` (full-height `TextField`). Guards unsaved edits (`_isDirty`) on mode switch and back navigation (`PopScope`).
- **`NoteEditorScreen`**: Creation-only screen writing directly to `notesProvider.notifier.createNote`, rejecting blank bodies.
- **`LogScreen`**: `ChoiceChip` filter bar (`Today`, `This Week` = rolling 7 days, `This Month` = rolling 30 days, `All`), groups entries by local day header (`Today`, `Yesterday`, `Tomorrow`, or `EEEE, MMM d`), supports swipe-to-delete (`LogEntryTile`) and modal `QuickLogSheet`.
- **`StatsScreen`**: `SegmentedButton` for `StatsRange.week` / `StatsRange.month`, `_HeroStreakCard`, 2x2 `_SummaryGrid` (tabular figures), and `_ActivityChart` (`BarChart` for week, curved `LineChart` for month).

### Theming (`core/theme/`)
- `AppTheme.light` and `AppTheme.dark` configure Material 3 `ColorScheme`, `AppBarTheme`, `CardThemeData` (16dp radius, 1px outline, 0 elevation), `NavigationBarThemeData`, `InputDecorationTheme`, `FilledButtonThemeData`, and `SnackBarThemeData`.
- `AppPalette` (`ThemeExtension`) supplies dark-mode-aware semantic colors (`AppPalette.of(context)`), used by `TaskTile`, `LogEntryTile`, `StreakBadge`, and `_HeroStreakCard`.

---

## 8. Module Design, Seams & Testing Strategy

Using `codebase-design` terminology (**Module**, **Interface**, **Implementation**, **Depth**, **Seam**, **Adapter**, **Leverage**, **Locality**):

### Module Depth Assessment

| Module | Depth | Assessment |
| --- | --- | --- |
| `AppDateUtils` | **Deep** | 7 simple helpers hide calendar math and UTC-normalized DST safety; leveraged across 4+ features. |
| `PlannerGrouping`, `StreakCalculator`, `StatsCalculator` | **Deep** | Pure single-method interfaces (`group` / `calculate`) encapsulating sorting, grace-window, and zero-fill time-series logic with zero I/O. |
| `AppDatabase` | **Deep** | Single `open({factory, path})` interface hides PRAGMA setup, DDL, indexing, and versioned migration execution. |
| `PlannerRepository` | **Mixed / Shallow wrapper** | `completeTask` and `reopenTask` hold real transactional depth, but `getAllTasks`/`createTask`/`updateTask`/`deleteTask` are 1:1 pass-throughs to `TaskRepository`, `getLogEntries` duplicates `LogRepository.getAll`, and `completeTask` duplicates `LogRepository.create` SQL directly instead of calling `LogRepository(txn)`. |
| `LogScreen` / `NotesScreen` / `StatsScreen` | **Overloaded** | Mix UI rendering with domain/formatting logic (`_filterEntries`, `_groupByDay`, `_noteHeading`) and bundle multiple screens/charts into single 360–550 line files. |

### Key Seams & Test Coverage

The codebase uses two testing seams across 8 test files (plus 2 helper files under `test/helpers/`, 40 tests total):
1. **Local-substitutable Database Seam (`AppDatabase.open` + `databaseProvider`)**:
   - Exercised in `test/repositories_test.dart` via `test/helpers/in_memory_database.dart` (`sqflite_common_ffi` + `inMemoryDatabasePath`) to verify transactional completion, idempotency, reopening, `ON DELETE SET NULL` preservation, and quick logs.
   - `test/helpers/widget_test_app.dart` provides `buildAppWithInMemoryDb()` overriding `databaseProvider`, though current widget tests use notifier overrides instead.
2. **Riverpod Notifier Overrides**:
   - `test/widget_test.dart` overrides `plannerProvider`, `logProvider`, `streakProvider` with in-memory fakes (note: `FakePlannerNotifier` reimplements `completeTask` transaction logic).
   - `test/notes_navigation_test.dart` overrides providers with empty fakes to test route transitions and FAB Hero tags.
   - `test/notes_markdown_test.dart` overrides `notesProvider` with `_SeededNotesNotifier` to test Reading/Writing mode switching, unsaved dialogs, dark theme styling, and unsafe link scheme filtering.
3. **Direct In-Process Unit Tests**:
   - `test/app_date_utils_test.dart`, `test/planner_grouping_test.dart`, `test/streak_calculator_test.dart`, `test/stats_calculator_test.dart`.

---

## 9. Known Issues, Spec Drift & Rebuild/Update Guide

### Concrete Bugs & Inconsistencies in Current Code

1. **Stale `streakProvider` after mutations** (`lib/features/log/application/streak_provider.dart`, `planner_provider.dart`, `log_provider.dart`)
   - `StreakNotifier` watches `logRepositoryProvider.future` rather than `logProvider.future`, and neither `PlannerNotifier` nor `LogNotifier` invalidates `streakProvider`.
   - **Fix:** Have `StreakNotifier.build()` `await ref.watch(logProvider.future)` and compute `StreakCalculator.calculate(logs, DateTime.now())`, removing direct DB reads from `StreakNotifier`.
2. **Mislabelled Hero Streak Card** (`lib/features/stats/presentation/stats_screen.dart` lines 131–145)
   - Displays `'$currentStreak completed'` and `'Best day: $longestStreak'` when `currentStreak` and `longestStreak` are counts of **consecutive days**, not completions.
   - **Fix:** Update labels to e.g. `'$currentStreak day streak'` and `'Longest streak: $longestStreak days'`.
3. **DST-unsafe & duplicated date math in `StatsNotifier`** (`lib/features/stats/application/stats_provider.dart` lines 37–48)
   - Re-implements `_startOfWeek`, `_startOfMonth`, `_daysInMonth` locally, using `day.subtract(Duration(days: ...))` instead of `AppDateUtils.startOfWeek/startOfMonth/daysInMonth`.
4. **Fire-and-forget task completion UI feedback** (`lib/features/planner/presentation/planner_screen.dart` lines 138–148)
   - `_toggleComplete` does not `await` `reopenTask`/`completeTask` and uses `task.isCompleted` synchronously for snackbar copy, masking DB errors.
5. **Filter semantics mismatch (`LogScreen` vs `StatsNotifier`)**
   - `LogScreen` ("This Week" / "This Month") filters rolling 7-day / 30-day windows (`daysAgo < 7`, `daysAgo < 30`), whereas `StatsNotifier` ("Week" / "Month") uses calendar Monday-start weeks and calendar months. Aligning both on `AppDateUtils` calendar boundaries (or labeling rolling windows explicitly) removes user confusion.
6. **Non-unique `Dismissible` keys** (`lib/shared/widgets/task_tile.dart`, `lib/shared/widgets/log_entry_tile.dart`)
   - `ValueKey(title)` and `ValueKey('$title-$timeLabel')` collide if two tasks share a title or two logs occur in the same minute with the same title. Pass entity `id` (or a `Key`) from callers.
7. **Fragile `/task/:id/edit` route contract** (`lib/core/router/app_router.dart` lines 73–78)
   - Passes `state.extra as TaskFormArgs?` instead of resolving `:id` from `plannerProvider`; deep-linking or state restoration without `extra` silently opens a blank "New Task" form.
8. **Partial `AppPalette` adoption**
   - `PlannerScreen` section headers use `colorScheme.error` / `primary` / `outline` and `StatsScreen` charts use `colorScheme.primary` instead of `AppPalette.of(context).overdue` / `today` / `upcoming` / `chartPrimary`.
9. **Documentation drift**
   - `PLAN.md`, `DESIGN.md`, and `review.md` reflect pre-MVP / pre-Notes plans (e.g., `review.md` says SQLite and Riverpod are not implemented; `DESIGN.md` describes 3 tabs, swipe-to-complete, `StatCard`/`EmptyState` in `shared/widgets/`, and a Planner summary strip). Treat `lib/` + `tickets/` as canonical and retire or update those docs.

### Blueprint for Rebuilding or Updating

If **updating incrementally** (keep existing stack):
1. **Fix reactive graph first:** Switch `StreakNotifier` to watch `logProvider.future` and remove `PlannerNotifier.createTask`'s spurious `_invalidateLog()`.
2. **Deepen & deduplicate data layer:** Remove `PlannerRepository`'s pass-through methods and `taskRepositoryProvider` (or have `TaskRepository` own task CRUD and a small `CompletionService`/`PlannerRepository` coordinate `TaskRepository(txn)` + `LogRepository(txn)` inside `db.transaction`), eliminating raw SQL in `PlannerRepository`.
3. **Fix domain/UI bugs:** Replace `StatsNotifier` date helpers with `AppDateUtils`; fix `_HeroStreakCard` copy; pass unique entity-ID `Key`s to `TaskTile`/`LogEntryTile`; align `LogScreen` date filters and extract pure `LogGrouping` into `log/domain/` for unit testing.
4. **Split large screens & fix routing:** Extract `NoteDetailScreen` to `features/notes/presentation/note_detail_screen.dart` and `_ActivityChart` to `features/stats/presentation/widgets/activity_chart.dart`; make `TaskFormScreen` accept `taskId` and load from `plannerProvider`.
5. **Shift widget tests to the DB seam:** Use `buildAppWithInMemoryDb()` (`test/helpers/widget_test_app.dart`) for integration-style widget tests instead of duplicating repository transaction logic in `FakePlannerNotifier`.

If **rebuilding from scratch** (or expanding to Web / Sync / Reminders):
1. **Abstract persistence behind a conditional platform factory + repository ports** only if adding a second storage backend (e.g., IndexedDB/Drift-WASM for Web or remote sync), keeping single-SQLite simplicity otherwise.
2. **Introduce a `Clock` / `DateTime Function()` dependency** into `StreakNotifier`, `StatsNotifier`, and `PlannerScreen` so midnight-rollover and timezone behavior can be deterministically tested and refreshed on app resume (`AppLifecycleState.resumed`).
3. **Model `Note` title/preview and Markdown tasks explicitly** if expanding Notes (e.g., interactive Markdown task checkboxes in Reading mode, note search, or linking notes to tasks).
4. **Normalize `LogEntry` duration & `StatsCalculator` completion rate**: Separate task-based completion rate (`completedTasks / totalTasks`) from total activity count (`logs.length`, which includes quick logs) so completion rate stays bounded in `[0, 1]`.
