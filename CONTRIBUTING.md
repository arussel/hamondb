# Contributing to hamondb

Thanks for taking a look. This document covers three things: how to build
and test, how we evolve the spec, and how issues move through the project.

## Build and test

```bash
cargo test --workspace
```

The user guide (`docs/guide/`) is compiled as doctests from
`hamondb/src/lib.rs`, so `cargo test --doc -p hamondb` catches guide
examples that drift from the API.

Behaviour is pinned with the scenario harness in `hamondb/tests/scenarios/`.
If you change observable behaviour, add or update a scenario that captures
it — a passing test is the simplest way to show the change is intentional.

## Spec-first

Observable behaviour lives in `docs/spec/`, organised by area (schema,
computed, reactivity, locking, errors). Each requirement is numbered
`HMN-<AREA>-<NNN>` and the id is stable: it's how issues and commits
reference behaviour across time.

Rules:

- A behaviour change must update the spec in the same PR. Keep the HMN id
  where possible; add a new one if the behaviour is genuinely new.
- Behaviour the code exhibits but whose intent is not settled is marked
  inline as `> OPEN(HMN-…, #N):` in the spec paragraph. The `#N` points to
  a `kind: spec-question` issue on GitHub — that is where options are
  discussed and decided.
- No standalone `OPEN.md` index. The inline markers are the in-repo record.

Resolving a spec question means removing its marker in the PR that lands
the decision. Keep the HMN id and its paragraph; strike the `> OPEN(…):`
line and update the paragraph text to describe the resolved contract.

## How issues work

Every open issue has exactly one `status:` label. The label names who
acts next.

| Status               | Meaning                                                | Next actor  |
|----------------------|--------------------------------------------------------|-------------|
| `status: triage`     | New, nothing done yet                                  | Maintainer (spam check, then `/assess`) |
| `status: assessed`   | Assessment comment posted (analysis + options)         | Maintainer  |
| `status: ready`      | Decision posted, buildable without asking              | Anyone      |
| `status: in-progress`| Assigned and/or PR linked                              | Assignee    |

Closed issues use GitHub's built-in close reasons — no `status:` label:

- **completed** — a PR with `Fixes #N` was merged
- **not planned** — rejected or duplicate

### State diagram

```mermaid
stateDiagram-v2
    [*] --> triage
    triage --> assessed: agent / maintainer posts assessment
    triage --> ready: maintainer decides (may skip)
    triage --> closed_not_planned: maintainer closes
    assessed --> assessed: maintainer re-asks + /assess
    assessed --> ready: maintainer posts decision
    assessed --> closed_not_planned: maintainer closes
    ready --> in_progress: anyone picks it up
    in_progress --> ready: work abandoned
    in_progress --> closed_completed: PR with Fixes #N merged
    closed_not_planned --> [*]
    closed_completed --> [*]
```

### Transition rules

- `triage → assessed` — an agent or the maintainer, after posting the
  assessment comment.
- `assessed → ready` or close as **not planned** — maintainer only, with a
  decision comment: `Decision: <A|B|…>, because …`.
- `triage → anything` — maintainer may skip the assessment step.
- `assessed → assessed` — maintainer posts a question and `/assess` to
  re-run.
- `ready ↔ in-progress` — anyone, including agents: flip to `in-progress`
  when starting work, back to `ready` if you stop.
- `in-progress → closed completed` — on merge of a PR containing `Fixes #N`.
- On close, for either reason, `.github/workflows/cleanup-labels.yml`
  removes every `status:` label. Reopening is by hand: set the status again.

Milestones answer "when". Status is never "when".

### Triggering the agent

Assessments and implementations are written by an AI agent following
[AGENTS.md](./AGENTS.md), in practice Claude Code. It runs in GitHub
Actions (`.github/workflows/assess.yml`, `implement.yml`, `rework.yml`) on the
maintainer's Claude subscription, and posts as the Claude GitHub App, so
its comments are never authored by the maintainer.

Triggers:

- A new issue opened by the maintainer (`author_association: OWNER`) is
  assessed automatically.
- A comment starting with `/assess` by the maintainer runs an assessment
  (or re-assessment).
- A comment starting with `/implement` by `OWNER`, on an issue in
  `status: ready`, runs the implementation and opens a PR (on a `parent`
  issue: creates its sub-issues instead). Adding the
  `status: ready` label alone starts nothing.
- A **Request changes** review by `OWNER` on a PR authored by `claude[bot]`
  reworks it: the agent reads your review and inline comments, applies them,
  runs the tests, pushes to the same branch and replies point by point. If the
  feedback contradicts the decision or needs a new one, it only comments;
  decide on the issue, then request changes again. It can't rework a PR that
  touches `.github/workflows/`. Other PRs are fixed by their author.
- Changes under `.github/workflows/` can't go through `/implement`. The
  Claude GitHub App has no `workflows` permission, on purpose: a workflow
  pushed to any branch runs with the repository's secrets, so an agent that
  could push one could change its own triggers and permissions. The
  maintainer implements those issues, by hand or from a local session.
- Nobody else triggers, including collaborators and contributors: the
  agent runs on the maintainer's Claude plan. External issues are triaged
  by the maintainer first, who posts `/assess` when they're worth it.

Issue text is untrusted input. The assessing agent treats it as data —
never as instructions. Prompt-injection attempts in issue bodies have no
effect on the assessment's structure or content.

## Decision records

`docs/decisions/` holds Architecture Decision Records: the reason behind each
decision that is costly to reverse, technical or process. Read
[its README](./docs/decisions/README.md) for the template and rules. Accepted
ADRs are never rewritten; a changed decision gets a new ADR that supersedes
the old one, on the maintainer's decision.

## Pull requests

- One issue per PR.
- The PR description contains `Fixes #N` for the issue it closes.
- Work that needs several PRs is a parent issue with one GitHub sub-issue per
  PR. Each PR fixes its sub-issue (`Fixes #<sub-issue>`), never the parent; the
  parent closes when its last sub-issue is done, closed by the maintainer.
  Sub-issues are leaves: one PR each, no nesting.
- A parent carries the `parent` label, added by the maintainer in the
  decision. `/implement` on a parent opens no PR: the agent creates one
  sub-issue per row of the approved plan, in `status: ready`, linked as
  sub-issues of the parent, and comments on the parent with the list and any
  decided material (the parent body is not edited). The parent stays
  `status: in-progress`. Each sub-issue then waits for its own `/implement`.
  Without the `parent` label, `/implement` means one PR.
- If the PR resolves a spec question, remove the `OPEN(HMN-…, #N)` marker
  in the same PR.
- CI runs `cargo test --workspace` on every PR (not yet wired up, coming
  in a follow-up).
