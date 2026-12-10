# 0006. An assessment is a comment, not an edit of the issue body

- **Status:** Accepted
- **Date:** 2026-11-25
- **Sources:** #13, #14

## Context
The agent assesses each issue before the maintainer decides. The assessment
could be written into the issue body or posted as a comment.

## Decision
An assessment is one comment following `docs/agents/assess-issue.md`. The
agent never edits the issue body. The comment ends with the commit it was
assessed at. A re-assessment is a new comment; earlier assessments are not
edited.

## Consequences
- The author's text stays intact, and the thread shows what was known when.
- Each assessment is pinned to a commit, so a reader can tell whether it is
  stale.
- The reader must read the thread, not one document, to see the current
  picture.
