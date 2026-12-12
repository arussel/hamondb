# 01 — Tables and keys

Hamon stores your data in **tables**. A table is a plain Rust struct; each
instance of it is a **row**, found by its **primary key**. A row's fields are
**columns**, and a table may also declare **secondary indexes** to find rows
by a column's value. You declare all of this with `#[derive(Table)]` on the
struct, then register the table on the builder when you set Hamon up (what
registration guarantees is in chapter 06). Declarations are checked when the
program is compiled, so most mistakes below are compile errors, not run-time
failures. For worked examples see the [guide](../guide/).

## Declaring a table

### The primary key

Every table has one primary key: the field marked `#[primary_key]`. A struct
with no such field does not compile (error `No primary key found`).
<sub>HMN-SCHEMA-001</sub>

The primary key type is the type of the `#[primary_key]` field. It must be
`Eq + Hash + Clone + Send + Sync + 'static`; the compiler checks these bounds
where the table is declared. <sub>HMN-SCHEMA-002</sub>

The derive supports a single `#[primary_key]` field. For a composite key,
implement `Table` by hand and use a tuple of columns as the key.
<sub>HMN-SCHEMA-003</sub>

> **Open question** — OPEN(HMN-SCHEMA-003, #35): the derive does not reject
> two `#[primary_key]` fields: it silently uses the last one. Should it
> refuse to compile instead?

### Columns

Each field gives the table a column, except fields marked `#[skip]`. For a
field `name: FieldType`, the derive generates a constant
`<SHOUTY_SNAKE_CASE_NAME>` of type `Column<Self, FieldType>`, the handle you
use to read that column. <sub>HMN-SCHEMA-004</sub>

A column's `id` is its position among all the struct's fields in declaration
order, including `#[skip]` fields. Reordering fields, or inserting one, changes
the ids of other columns, so code that stores column ids outside the program
breaks when the struct changes. <sub>HMN-SCHEMA-005</sub>

> **Open question** — OPEN(HMN-SCHEMA-005, #4): a column's `id` is in effect
> its position in the struct. Is that meant to be part of the public contract,
> or an internal detail that could change to another scheme (for example a
> stable hash of the field name)?

A field marked `#[skip]` is stored in the struct and can be cloned with it,
but it has no column handle. It cannot be read through a column handle and
cannot be named as a dependency of a computed column. <sub>HMN-SCHEMA-006</sub>

`#[skip]` cannot be combined with `#[primary_key]`, `#[index]` or
`#[computed]` on the same field: that is a compile error.
<sub>HMN-SCHEMA-007</sub>

### Secondary indexes

`#[index]` on a field `foo: V` generates a constant `FOO_IDX` of type
`Index<Self, V>`, used to look up rows by value. `#[index(NAME)]` gives the
constant the name `NAME` instead. Each index of a table gets a numeric id,
assigned in declaration order starting at 0. <sub>HMN-SCHEMA-008</sub>

The value type of an index is exactly the type of its field. A lookup must
pass a value of that exact type: passing a different type, such as `&i32` for
a `u32` index, is a compile error. <sub>HMN-SCHEMA-009</sub>

## Slots and resources

A **slot** holds one value that is not part of any table, such as a global
setting. A **resource** is a value shared with your code, such as a
connection pool, which Hamon holds but does not track for changes. Both are
declared with a macro, in the same way a table is.

`slot!(vis NAME: Type)` declares a slot: a constant `NAME` of type
`Slot<Marker, Type>`, where the marker is a new type made by the macro. The
slot's name is built from the module path and `NAME`. The value type must be
`Clone + PartialEq + Send + Sync + 'static`. <sub>HMN-SCHEMA-014</sub>

`resource!(vis NAME: Type)` declares a resource: a constant `NAME` of type
`Resource<Marker, Type>`. The value type must be `Send + Sync + 'static`.
<sub>HMN-SCHEMA-015</sub>

A slot behaves as a table with exactly one row, and reading and writing it
follow the same rules as reading and writing a table. <sub>HMN-SCHEMA-018</sub>

> **Open question** — OPEN(HMN-SCHEMA-018, #5): because writing a slot is
> implemented as an update of that one row, a slot write goes through the full
> recompute-and-notify machinery, and a listener on the slot's row would fire
> (there is no supported public way to register one). Is this intended, or an
> accident of reusing the table code?
