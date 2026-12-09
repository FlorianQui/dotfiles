---
description: "Show diff of current working copy changes"
allowed-tools: ["Bash"]
argument-hint: "[change-id or path]"
---

# JJ Diff

Show the diff of changes in the current working copy or specific change.

With no arguments, shows working copy changes:
!jj diff

With arguments, shows diff for specific change or path:
!jj diff $ARGUMENTS