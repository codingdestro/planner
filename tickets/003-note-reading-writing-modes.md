# Add reading and writing modes for notes

**Type:** Feature  
**Priority:** High  
**Status:** Ready

## Summary

Let users switch between reading a formatted note and writing its Markdown
source.

## Scope

- Provide clear Reading and Writing modes in the note view.
- In Writing mode, edit the note's Markdown source in a multiline text editor.
- In Reading mode, display the rendered Markdown.
- Provide an explicit way to enter edit mode and return to reading mode.
- Save edits through the notes provider and communicate save failures.

## Acceptance criteria

- Reading mode renders the current saved note as formatted content.
- Writing mode shows and edits the underlying Markdown source.
- Switching modes does not discard unsaved edits without warning or an
  intentional save/cancel action.
- Saved changes remain after leaving and reopening the note.
- Mode controls have accessible labels and touch targets.

## Dependencies

- [Add local storage and state management for notes](001-notes-storage.md)
- [Add a Notes tab beside Planner](002-notes-tab.md)
- [Render Markdown in reading mode](004-markdown-rendering.md)
