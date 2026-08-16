# Review — Planner App Implementation

## What was added

### Project setup
- Added Flutter dependencies: `flutter_riverpod`, `go_router`, `sqflite`,
  `path`, `fl_chart`, `intl`, and `sqflite_common_ffi` for tests.
- Configured `.gitignore` for Flutter best practices.
- Added `PLAN.md` with feature roadmap and `DESIGN.md` with the visual system.

### Core structure
- `lib/app.dart` — `PlannerApp` root widget with light/dark themes and router.
- `lib/main.dart` — minimal entry point.
- `lib/core/theme/` — `app_colors.dart`, `app_dimens.dart`, `app_theme.dart`.
- `lib/core/router/app_router.dart` — `go_router` with bottom-nav shell.

### Shared widgets
- `TaskTile` — task row with completion checkbox, overflow menu, and swipe-to-delete.
- `LogEntryTile` — log entry row with time, duration, and notes.
- `StreakBadge` — flame streak indicator.

### Screens
- **Planner** (`/planner`) — today/overdue/upcoming sections, FAB, streak badge.
- **Log** (`/log`) — date filters, day grouping, quick-log placeholder, delete.
- **Stats** (`/stats`) — hero streak card, summary grid, week/month charts.
- **Task Form** (`/task/new`, `/task/:id/edit`) — title, notes, due date, validation.

## How it works

Navigation uses `StatefulShellRoute.indexedStack` for the three main tabs.
Task form routes live outside the shell and return typed results via
`context.push<TaskFormResult>()`, which the Planner screen uses to create or
update tasks.

Data is currently in-memory with hardcoded sample data. Streaks and stats are
visual placeholders until the persistence layer is wired up.

## Verification

- `flutter analyze` — no issues.
- `flutter test` — 5 tests passing.

## Known limitations

- Task data is not yet persisted to SQLite.
- Streak and stats values are hardcoded sample data.
- Quick log and log deletion do not yet affect the planner or stats.
- No Riverpod providers yet despite the dependency being installed.

## Next steps

1. Implement the SQLite database and repository layer.
2. Add Riverpod providers to replace in-memory state.
3. Connect task completion to real log entries.
4. Derive streaks and stats from log data.
5. Add unit tests for streak/stat calculation.
