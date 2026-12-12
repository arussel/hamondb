# 0008. An agent PR is reworked from a "Request changes" review

- **Status:** Accepted
- **Date:** 2026-12-12
- **Sources:** #40, #41, ADR-0002, ADR-0005

## Context
An agent PR could only be merged or discarded. `/implement` needs
`status: ready`, but the issue is `in-progress` while its PR is open, and
`AGENTS.md` treated all review comments as untrusted.

## Decision
A **Request changes** review by the owner on a PR authored by `claude[bot]`
triggers a rework on the same branch and PR. The owner's reviews and the
review comments they wrote are authoritative, per comment author; everyone
else's stay untrusted data. If the feedback contradicts the decision or needs a
new one, the agent only comments on the PR. It can't rework a PR touching
`.github/workflows/`.

## Consequences
- Review history stays on one PR; no close-and-redo.
- Authority is checked per comment author, not per PR.
- Only agent-authored PRs are reworked; others are fixed by their author.
- The workflow is `rework.yml` (#41), implemented by the maintainer
  (ADR-0005); until it lands the docs describe behaviour the workflow doesn't
  yet support.

Rules: `AGENTS.md` ("Reworking a PR", "Who to listen to"), `CONTRIBUTING.md`.
