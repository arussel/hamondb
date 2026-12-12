# Schema

Rules governing the shape of a table: how primary keys, regular columns,
computed columns, and indexes are declared and what constraints the
`#[derive(Table)]` macro enforces. Also covers slots and resources, which
share the `Table` machinery.

### HMN-SCHEMA-010 — `#[computed]` requires a same-named method
A field `foo: V` marked `#[computed]` requires a method
`fn foo(row: &Row<Self>, ctx: &Ctx) -> V` on the owning impl. The macro
references it by path; a missing method is a compile error at the
referencing site.

### HMN-SCHEMA-011 — Computed column initial value is overwritten
The value supplied at `insert`-time for a `#[computed]` field is discarded.
The computed function is evaluated during insert and its return value is
what is stored.

### HMN-SCHEMA-012 — Computed-column dependencies on other computed columns must be declared
A `#[computed]` field that reads another `#[computed]` field must list the
latter in `#[computed(DEP1, DEP2, …)]`. A read through `row.get(Self::DEP)`
of an undeclared computed column panics the compute function at runtime.

### HMN-SCHEMA-013 — Cycle rejection at build time
If `#[computed(…)]` declarations form a cycle, `HamonBuilder::build()`
panics with `computed column cycle detected`.

### HMN-SCHEMA-016 — Builder registration is single-use
`register_slot` panics with `slot already exists` when the same slot type
is registered twice. `register_resource` panics with `resource already
exists` likewise. `register_feeder` panics on duplicate name.

### HMN-SCHEMA-017 — Listener registration requires a prior table registration
`register_listener::<T>` panics with `table not registered` if the table
`T` has not been registered via `register_table` or `register` before the
listener call.

