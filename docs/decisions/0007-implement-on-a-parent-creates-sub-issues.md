# 0007. `/implement` on a parent issue creates its sub-issues

- **Status:** Accepted
- **Date:** 2026-12-12
- **Sources:** #23, #24, #12

## Context
`/implement` produces one PR. A parent issue has no PR of its own: once the
maintainer approves its plan, the work is creating one sub-issue per
deliverable. The `status: ready` rule says only the maintainer adds that
status, and ADR-0006 says the agent never edits an issue body.

## Decision
A parent is an issue with the `parent` label, added only by the maintainer in
the decision. `/implement` on it creates the sub-issues from the approved plan,
in `status: ready`: the parent's decision counts as the decision for each. This
is the one exception to "agents never add `status: ready`". Decided material
goes in the summary comment on the parent, not its body. Sub-issues are leaves
and each waits for its own `/implement`. Assessments state their shape (single
PR or parent) as a recommendation.

## Consequences
- Large work no longer needs a local session to create its sub-issues.
- The `ready` rule has one narrow exception, limited to sub-issues of a plan
  the maintainer approved.
- ADR-0006 is unchanged; the decided material is found in a comment, not the
  parent body.
- `implement.yml` must allow this path (#24, maintainer, ADR-0005); until then
  the docs describe behaviour the workflow doesn't yet support.

Rules: `AGENTS.md` ("Implementing a parent issue"),
`docs/agents/assess-issue.md` ("Shape").
