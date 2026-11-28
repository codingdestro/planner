# Add local storage and state management for notes

**Type:** Feature  
**Priority:** High  
**Status:** Ready

## Summary

Add a local-first notes data model and persistence layer so users can keep
ideas, informal task lists, and reminders independently of planner tasks.

## Scope

- Add a `notes` SQLite table and increment the database schema version.
- Add a migration that preserves existing task and log data.
- Add a note domain model, repository, and Riverpod provider following the
  existing feature structure.
- Support creating, reading, editing, and deleting notes.
- Store note bodies as plain Markdown source text.

## Acceptance criteria

- Notes survive app restarts using the existing local SQLite database.
- A note has a stable ID, body, and created/updated timestamps.
- Creating, editing, and deleting a note updates provider state and persisted
  data consistently.
- Existing databases upgrade without losing tasks or log entries.
- Empty note bodies are handled consistently by the data layer; UI validation
  can prevent saving blank notes.

## Dependencies

None.
