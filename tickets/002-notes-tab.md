# Add a Notes tab beside Planner

**Type:** Feature  
**Priority:** High  
**Status:** Ready

## Summary

Give users a dedicated Notes destination alongside Planner, while retaining
the existing Log and Stats destinations.

## Scope

- Add a Notes destination beside Planner in the app's primary navigation.
- Add a Notes screen that lists saved notes and offers an action to create one.
- Add note creation and editing flows backed by the notes provider.
- Show a useful empty state when the user has no notes.
- Keep the existing Planner, Log, and Stats routes and behavior available.

## Acceptance criteria

- Users can navigate between Planner and Notes from the primary navigation.
- The Notes screen displays saved notes and opens a selected note for editing
  or reading.
- Users can create, edit, and delete notes.
- Notes remain available after leaving and returning to the screen.
- The empty state explains how to create the first note.

## Dependencies

- [Add local storage and state management for notes](001-notes-storage.md)
