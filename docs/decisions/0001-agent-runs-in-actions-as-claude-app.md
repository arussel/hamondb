# 0001. The agent runs in GitHub Actions and posts as the Claude GitHub App

- **Status:** Accepted
- **Date:** 2026-11-26
- **Sources:** #15, #16

## Context
Assessments and implementations are written by an AI agent. The maintainer
wants it to run without a local session, and wants to tell at a glance which
text is theirs and which is the agent's.

## Decision
The agent runs in GitHub Actions (`.github/workflows/assess.yml`,
`implement.yml`) on the maintainer's Claude subscription, and posts as the
Claude GitHub App. Its output is never authored by `arussel`.

## Consequences
- Authority is checkable: `AGENTS.md` trusts decisions by `arussel` only, so
  an agent comment can never be mistaken for a decision.
- Agent runs spend the maintainer's plan, which motivates
  [0002](0002-only-owner-triggers-the-agent.md) and
  [0003](0003-implement-starts-with-a-comment.md).
- The App's token permissions limit what the agent can do; see
  [0005](0005-agent-cannot-change-workflows.md).
- Work done in a local session is authored by the maintainer and says so in
  its comments.

See `CONTRIBUTING.md`, "Triggering the agent".
