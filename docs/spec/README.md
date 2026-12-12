# Hamon specification

Hamon keeps live in-memory state correct. You declare your data as plain
structs (tables with primary keys and secondary indexes) and each derived
value as a function (a computed column). Hamon tracks what depends on what:
when something changes, it recomputes what depends on it and notifies the
listeners you registered. Locking is per row; there are no snapshots.

This specification states what Hamon **guarantees**. How it is written is
defined in [`STYLE.md`](STYLE.md). The user guide is in
[`../guide/`](../guide/).

## What Hamon promises

- Derived values are recomputed when the data they depend on changes, and
  never computed from stale inputs on purpose.
- Listeners are told about changes after they happen, in a defined order.
- Writers contend only when they touch the same row.
- Misuse is reported as an error where the API can return one, and otherwise
  fails loudly at setup rather than silently at run time.

Each promise is made precise, with a stable requirement id, in the chapters
below.

## Chapters

| Chapter | Answers |
|---|---|
| 01 Tables and keys | How do I declare a table, its key, columns and indexes? What are slots and resources? (not yet rewritten, see [`schema.md`](schema.md)) |
| 02 Reading and writing | What do insert / get / update / replace / delete / upsert / lookups do, and what do they return? (not yet rewritten, see [`errors.md`](errors.md), [`reactivity.md`](reactivity.md), [`locking.md`](locking.md)) |
| 03 Computed columns | How are derived values declared, when are they recomputed, and what may they read? (not yet rewritten, see [`computed.md`](computed.md)) |
| 04 Reacting to changes | When does a listener fire, with what, and in what order? (not yet rewritten, see [`reactivity.md`](reactivity.md)) |
| 05 Concurrency | What can run at the same time, what waits, and what can a reader observe? (not yet rewritten, see [`locking.md`](locking.md)) |
| 06 Lifecycle | What must be registered, when, and what happens at build and shutdown? (not yet rewritten, see [`schema.md`](schema.md), [`errors.md`](errors.md), [`reactivity.md`](reactivity.md)) |
| 07 Errors and failures | What does the error type promise, and what happens when user code panics? (not yet rewritten, see [`errors.md`](errors.md), [`reactivity.md`](reactivity.md)) |

[`COVERAGE.md`](COVERAGE.md) maps each requirement to its tests and code.

## Retired requirements

Ids of guarantees Hamon no longer makes. An id is never reused. Each entry
gives the id, why it was retired, and a link to the PR.

None yet.
