# Render Markdown in reading mode

**Type:** Feature  
**Priority:** High  
**Status:** Ready

## Summary

Render common Markdown formatting in note Reading mode while preserving the
original Markdown source for editing.

## Scope

- Add a Markdown rendering dependency suitable for Flutter.
- Render common constructs such as headings, paragraphs, emphasis, links,
  bulleted and numbered lists, and checkboxes where supported.
- Keep rendering within the app theme and support light and dark mode.
- Handle empty notes and malformed or unsupported Markdown gracefully.
- Keep Writing mode as source editing; live preview is out of scope.

## Acceptance criteria

- Common Markdown formatting is visibly rendered in Reading mode.
- Links are distinguishable and open through an appropriate safe link action.
- Long notes remain scrollable and respect system text scaling.
- Rendering works in light and dark themes.
- Markdown source is unchanged by switching to Reading mode.

## Dependencies

- [Add reading and writing modes for notes](003-note-reading-writing-modes.md)
