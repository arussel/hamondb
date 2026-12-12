# Decision records

An Architecture Decision Record (ADR) records one decision that is costly to
reverse, technical or process: what was decided, why, and what was traded
away. Issue and PR threads hold the discussion; the ADR holds the outcome so
that nobody has to dig for it.

Write an ADR when the maintainer decides something that would be expensive or
risky to undo, or whose reason someone will later wonder about. Don't write
one for routine changes.

## Files

One file per decision, named `NNNN-short-title.md`: a four-digit number,
assigned in order and never reused, then a short kebab-case title.

## Template

```markdown
# NNNN. Title

- **Status:** Accepted | Superseded by NNNN
- **Date:** YYYY-MM-DD
- **Sources:** #N, #M (issues, PRs, files the decision came from)

## Context
What forced the decision: the situation and the constraints.

## Decision
What we do, in one or two sentences.

## Consequences
What gets easier, what gets harder, what we gave up. Link to the
documents that state the resulting rules instead of copying them.
```

## Rules

- **Accepted ADRs are never rewritten.** If a decision changes, add a new ADR
  that supersedes the old one, and change only the old one's status line to
  `Superseded by NNNN`.
- **Superseding needs a maintainer decision** that says so. An agent doesn't
  supersede an ADR on its own.
- **Every change is checked against the accepted ADRs.** Assessments list the
  relevant ones (`docs/agents/assess-issue.md`); a PR contradicts none, or adds
  the superseding ADR (`AGENTS.md`, "Implementing an issue").

## Index

| ADR | Decision |
|---|---|
| [0001](0001-agent-runs-in-actions-as-claude-app.md) | The agent runs in GitHub Actions and posts as the Claude GitHub App |
| [0002](0002-only-owner-triggers-the-agent.md) | Only the owner can trigger the agent |
| [0003](0003-implement-starts-with-a-comment.md) | Implementation starts with `/implement`, not the `status: ready` label |
| [0004](0004-pin-the-rust-toolchain.md) | CI and agent runs pin the Rust toolchain |
| [0005](0005-agent-cannot-change-workflows.md) | The agent can't change `.github/workflows/` |
| [0006](0006-assessment-is-a-comment.md) | An assessment is a comment, not an edit of the issue body |
| [0007](0007-implement-on-a-parent-creates-sub-issues.md) | `/implement` on a `parent` issue creates its sub-issues in `status: ready` |
| [0008](0008-rework-from-a-request-changes-review.md) | An agent PR is reworked from an owner's "Request changes" review |
