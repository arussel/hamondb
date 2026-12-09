# 0004. CI and agent runs pin the Rust toolchain

- **Status:** Accepted
- **Date:** 2026-11-26
- **Sources:** #16 (introduced the pin); #17, #18 (context: compiler output differed between stable and nightly)

## Context
The compile-fail tests compare compiler output (`.stderr` files). That output
changes between Rust releases, so a floating toolchain makes tests fail
without any change in the repository. #17 and #18 hit this: the output
differed between stable and nightly.

## Decision
CI and agent runs use a pinned toolchain, currently 1.98.1 (`ci.yml`,
`assess.yml`, `implement.yml`). The pin is bumped together with the
`.stderr` files.

## Consequences
- Test results depend on the repository's state, not on the day.
- A toolchain bump is a deliberate change: update the pin in every workflow
  and regenerate the expected output.
- Local runs on another toolchain may see compile-fail differences.
- Changing the pin touches `.github/workflows/`, so the maintainer does it
  ([0005](0005-agent-cannot-change-workflows.md)).
