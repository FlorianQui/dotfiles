---
description: "Create a new jj change with conventional commit format"
allowed-tools: ["Bash"]
argument-hint: "<type>(<scope>): <description>"
---

# JJ Commit

Create a new Jujutsu change following conventional commit format: `<type>(<scope>): <description>`

Commit types:
- `feat`: New features
- `fix`: Bug fixes  
- `refactor`: Code restructuring without behavior changes
- `perf`: Performance improvements
- `docs`: Documentation updates
- `test`: Test-related changes
- `build`: Build system or dependency changes
- `style`: Code formatting changes

Usage: `/jjcommit feat(task): add notification system`

!jj commit -m "$ARGUMENTS"