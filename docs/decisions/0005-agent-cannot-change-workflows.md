# 0005. The agent can't change `.github/workflows/`

- **Status:** Accepted
- **Date:** 2026-12-09
- **Sources:** #19, #20 (the rationale was added in #20); #16

## Context
A workflow pushed to any branch runs with the repository's secrets. An agent
that could push one could change its own triggers and permissions, and with
them [0002](0002-only-owner-triggers-the-agent.md).

## Decision
The Claude GitHub App token has no `workflows` permission, on purpose. Issues
that change `.github/workflows/` are implemented by the maintainer, by hand or
from a local session, not with `/implement`.

## Consequences
- An agent can't widen its own access, whatever it is told.
- Workflow changes (including toolchain bumps,
  [0004](0004-pin-the-rust-toolchain.md)) wait for the maintainer.
- Assessments say when an option touches `.github/workflows/`
  (`AGENTS.md`, "Workflow files").

See `CONTRIBUTING.md`, "Triggering the agent".
