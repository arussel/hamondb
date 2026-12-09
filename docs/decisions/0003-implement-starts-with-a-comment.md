# 0003. Implementation starts with `/implement`, not the `status: ready` label

- **Status:** Accepted
- **Date:** 2026-11-26
- **Sources:** #15, #16

## Context
An issue reaches `status: ready` when the maintainer writes a decision. An
obvious design starts the implementation when the label is added. But a
decision can be made well before the maintainer wants to spend plan usage on
the work.

## Decision
Implementation starts with a comment starting with `/implement` by the owner,
on an issue in `status: ready`. Adding the label starts nothing.

## Consequences
- The maintainer chooses when plan usage is spent, separately from when the
  decision is made.
- One more step per issue: a decided issue waits until someone comments.
- `ready` means "decided", not "running"; the agent moves it to
  `in-progress` when it starts.

See `CONTRIBUTING.md`, "Triggering the agent".
