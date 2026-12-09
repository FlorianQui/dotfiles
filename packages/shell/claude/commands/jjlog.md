---
description: "Show commit history with optional arguments"
allowed-tools: ["Bash"]
argument-hint: "[--revisions REVSET] [--limit N] [--oneline] [path]"
---

# JJ Log

Show the commit history with various formatting options. Supports jj revsets for filtering.

With no arguments, shows recent changes:
!jj log --limit 10

With arguments, customize the output:
!jj log $ARGUMENTS

## Crate Scope Filtering

Use jj revsets with `description()` function to filter by conventional commit scope:

- `description(glob:"*(task):*")`: All task crate changes

## Common Options

- `--revisions REVSET`: Filter using jj revset expressions
- `--limit N`: Show only N most recent changes
- `--oneline`: Compact one-line format
- `--stat`: Include file change statistics
- `path`: Show changes affecting specific path

## Examples

- `/jjlog --revisions 'description(glob:"*(notify):*")' --limit 5`: Recent notify changes
- `/jjlog --revisions 'description(glob:"*(task):*")' --oneline`: All task changes (compact)
- `/jjlog --limit 20 --stat`: Recent changes with file stats
