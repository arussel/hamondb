# 0002. Only the owner can trigger the agent

- **Status:** Accepted
- **Date:** 2026-11-26
- **Sources:** #16 (second commit, "Restrict agent triggers to the repository owner")

## Context
Each agent run spends the maintainer's Claude plan
([0001](0001-agent-runs-in-actions-as-claude-app.md)). The first version of
the workflows let collaborators trigger it too.

## Decision
Workflows run only when the triggering author has
`author_association == 'OWNER'` (`assess.yml`, `implement.yml`). Collaborators
and contributors don't trigger the agent.

## Consequences
- Nobody else can spend the plan.
- External issues wait for the maintainer, who posts `/assess` when they are
  worth it. A trusted collaborator can't start a run without the maintainer.
- Issue text from others stays untrusted data, which also limits
  prompt injection.

See `CONTRIBUTING.md`, "Triggering the agent".
