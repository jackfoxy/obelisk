# Preliminaries

## Introduction

A _first principles_ approach guided the design and implementation of the _urQL_ query language and Obelisk RDBMS. Where the original SQL design was hurried or neglected theoretical considerations (like nullable columns) urQL emphasizes set and relational theory, composability, and type safety. Influenced by _The Third Manifesto_ (Darwen and Date), urQL is closer to the ideal _Query Language_ that Codd and Date would have endorsed than SQL.

An Urbit-native RDBMS implementation presents new opportunities for cross-application composability. Any desk's data persisted to an RDBMS is readily available for _mash up_ apps and _ad hoc_ queries, and has search functionality already built-in.

## Functionality

The Urbit RDBMS, Obelisk, consists of:

1. A scripting query language, urQL, and parser.
2. A database engine, Obelisk.
3. A front-end agent app using the parser and Obelisk APIs.

The scripting language, _urQL_, is derived from SQL with a few significant variations that enhance readability, promote composability, and are consistent with underlying theory.

* Queries are constructed in FROM..WHERE..SELECT.. order, mirroring the order of events in plan execution.

* All observable results from Obelisk, whether from a Table, View, or any Query, are proper _sets_ with no duplicate rows, unlike SQL which routinely returns duplicate rows.

* Columns are typed atoms.

* Table definitions do not permit nullable columns.

* All user-defined names, except aliases, follow the hoon term naming standard.

* Functions, apart from the simplest ones, are grouped in their own clause and inlined into SELECT and predicate clauses by alias.

* Inlined sub-queries are prohibited. JOINs and/or Common Table Expressions accommodate all related use cases.

* Predicates can reference CTEs for certain use cases.

* Relational division is supported with the DIVIDED BY and DIVIDED BY WITH REMAINDER operators.

* Reading and/or updating data on foreign ships is permissible if the ship's pilot has granted permission. Cross database joins are allowed, but cross ship joins are not. (Not yet implemented in Obelisk.)

* Views cannot be defined on foreign ship databases, and a view may only reference relations in its own database.

* Queries can operate on previous database states (schema versions and persisted data) through the the AS OF clause.)

## Obelisk Actions

Pokes to the `%obelisk` agent use the `%obelisk-action` mark. Client programs
may submit urQL text, submit parsed commands, or parse urQL without executing
it.

```hoon
[%script default-database=@tas format=result-format urql=tape]
[%cmd-list format=result-format cmds=(list command)]
[%parse default-database=@tas urql=tape]
```

| Action | Operation |
| :----- | :-------- |
| `%script` | Parse and execute `urql`, qualifying unqualified objects with `default-database`. |
| `%cmd-list` | Execute a pre-parsed `(list command)` without invoking the parser. |
| `%parse` | Parse `urql` and return `(list command)` without executing it. |

`%script` and `%cmd-list` accept the following result formats:

```hoon
+$  result-format
  ?(%vector %markdown %html %wain %manx %tape %json %csv %tab %spac %raw)
```

| Format | Representation |
| :----- | :------------- |
| `%vector` | Typed row vectors in `%result-set` results. |
| `%markdown` | GitHub Flavored Markdown tables in `%message` results. |
| `%html` | HTML `<table>` markup, without a document wrapper, in `%message` results. |
| `%manx` | Serialized Manx `<table>` nodes, without an outer wrapper, in `%message` results. |
| `%wain` | Header and data rows built as cords, with one space between columns. |
| `%tape` | Header and data rows with one space between columns and one line feed between rows. |
| `%json` | An outer JSON array of table arrays, whose rows are objects keyed by column name. |
| `%csv` | Comma-separated header and data rows and one line feed between rows.|
| `%tab` | Header and data rows with one horizontal tab between columns and one line feed between rows. |
| `%spac` | Header and data rows with one space between columns and one line feed between rows. |
| `%raw` | Unformatted `%relations`, preserving column schemas and schema-indexed data rows. |

Formatted results produce one table or row block for each column schema.
Ordered output with multiple column schemas is one table holding the columns
of every schema, in row order; a column absent from a row's schema is an
empty cell (`null` in `%json`). `%vector` and `%raw` keep each row's own
schema. `%parse` does
not accept a result format. `%test` is reserved for Obelisk's test code; the
legacy `%tape`, `%tape-print`, and `%commands` actions are deprecated.

## urQL language diagrams and general syntax

* \[ ] indicate optional entries.
* { } nest options | delimited. If there is a default, it is the first entry.
* In some cases { } groups a portion of the diagram to indicate optional repeating [ ,...n ].
* \<...> Represents a user-supplied argument that either expands to a diagram defined elsewhere or hints at user input, e.g. `<alias>`, `<new-table>`.
* Text outside of brackets represents required keywords.
* Keywords are represented in uppercase. Uppercasing is not a requirement, but is strongly suggested for readability.
* All whitespace is treated the same; a single space or line feed suffices.
* Whitespace around delimiting `;` and `,` is optional.
* Whitespace is required on the outside of parentheses and optional on the inside.
* Multiple commands must be delimited by `;`.
* All object names follow the hoon rules for terms, i.e. character set restricted to lower-case alpha-numeric and hyphen characters and first character must be alphabetic.
* Column, table, and other aliases offer an alternative to referencing the qualified object name. They follow the hoon term naming standard, except that upper-case alphabetic characters are allowed. Alias evaluation is case agnostic, e.g. `t1` and `T1` represent the same alias. Aliases can be referenced in clauses subsequent to the defining clause.
* Qualified object names without the database specified assume the default database.
* All Views in the database *sys* and namespace *sys* are system-owned and read-only for all user commands. 
*  User-defined databases may not specify the namespace *sys*.

## Common documentation structures

The following are some common language structures used throughout the reference.

```
<db-qualifier> ::=
  { <database>.<namespace>.
  | <database>..
  | <namespace>. }
```

**\<db-qualifier>** provides the fully qualified path prefix to a `<table>` or `<view>` object on the host ship.

`<database>` defaults to the current-database property of the Obelisk agent.

`<namespace>` defaults to 'dbo' (database owner).

```
<ship-qualifier> ::=
  { @p.<database>.<namespace>.
  | @p.<database>..
  | <db-qualifier> }
```

**\<ship-qualifier>** adds ship qualification to the database/namespace qualifier.

```
<cte> ::=
  <query> [ AS ] <alias>
```
**\<cte>** produces a row result set, `<relation>`, for further manipulation by other CTEs, JOINS, SELECT clauses, or predicates.

`<query> ::=` from crud-txn diagram. (More on `<query>` under `<relation>`.)

`<alias> ::= @t` case-agnostic, see alias naming discussion above.

CTEs are always referenced by alias, never inlined.

```
<relation> ::=
  [ <ship-qualifier> ]{ <table> | <view> }
  | <cte>
  | *
```
**\<relation>** is sets of data cells arranged as row sets (of one or more row types), either as an interim result type or end result.

Each simple row type is itself a set defined by its component columns (and literals). Rows of `<relation>`s that are not also `<table>`s may be of varying length (jagged). Hence the row type of a `<relation>` may be a union type.

The order of rows may be determined in the `<query>` command by an ORDER BY clause, and so in the case of ordering `<relation>`s are not strictly *sets* (which have no defined order) in the mathematical sense.

When a `<view>` and a `<table>` have the same name within a namespace, `<view>` is said to "shadow" `<table>` wherever syntax accepts `<table>` or `<view>`. That is the `<view>` will be referenced and the `<table>` ignored. The exceptions are data manipulation commands, which always resolve to `<table>`; the body of the shadowing `<view>`, where its own name resolves to `<table>`; and scries, which read only tables and system views. See [View](/docs/d/obelisk/reference/ddl/view).

User-defined tables, `<table>`, are the sole source of content in an Obelisk database and the only manifestation of `<relation>` that is not the result of some computation (selecting data).

The `<query>` statement returns a `<relation>`, hence every `<relation>` is typed by one or more equivalent urQL `<query>` statements. This is true because every `<query>` statement is idempotent, provided all crud-txn objects are within the samve database. The idempotence guarantee does not extend to cross-database selections. (More on this in the section on __Time__.)

More generally, a `<relation>` is a user-defined table, view, common table expression, join, or result of a query. Most importantly, it is a proper set of its rows. 

```
<as-of> ::=
  AS OF { NOW
          | <timestamp>
          | n { SECOND[S] | MINUTE[S] | HOUR[S] | DAY[S] | WEEK[S] | MONTH[S] | YEAR[S] } AGO
          | <as-of-offset>
        }
```

Specifying **\<as-of>** overrides setting the schema and/or content timestamps in data and schema access and state changes.

`NOW` default, current computer time.

`<timestamp>` any valid time in @da format.

`n ... AGO` sets the schema and/or content (data) timestamp in state changes back from `NOW` according to the time units specified.

`<as-of-offset>` any valid timespan in @dr format; sets the schema and/or content timestamp in state changes back from `NOW`.

## Literals

urQL supports most aura types implemented in Urbit as literals for the INSERT and UPSERT commands, SELECT statement, and predicates. The *loobean* literals are Urbit's `%.y` and `%.n`. The legacy literals `Y` and `N` (either case) are also accepted; in predicates and scalar function arguments a bare `Y` or `N` is the loobean literal, so a column named `y` or `n` must be qualified there, e.g. `T1.y`. urQL supports some literal types in multiple ways. Dates, timespans, and ships can all be represented in INSERT and UPSERT without the leading **~**. Unsigned decimal can be represented without the dot thousands separator. In some cases the support between INSERT and SELECT is not the same.

Column types (auras) not supported for INSERT can only be inserted into tables through the API.

| Aura |     Description      |     INSERT         |     SELECT         |
| :--- |:-------------------- |:------------------ |:------------------ |
| @c   | UTF-32               | ~-~45fed. | **not supported** |
| @da  | date                 | ~2020.12.25 | ~2020.12.25 |
|      |                      | ~2020.12.25..7.15.0 | ~2020.12.25..7.15.0 |
|      |                      | ~2020.12.25..7.15.0..1ef5 | ~2020.12.25..7.15.0..1ef5 |
|      |                      | 2020.12.25 | 2020.12.25 |
|      |                      | 2020.12.25..7.15.0 | 2020.12.25..7.15.0 |
|      |                      | 2020.12.25..7.15.0..1ef5 | 2020.12.25..7.15.0..1ef5 
| @dr  | timespan             | ~d71.h19.m26.s24..9d55 | ~d71.h19.m26.s24..9d55 |
|      |                      | ~d71.h19.m26.s24 | ~d71.h19.m26.s24 |
|      |                      | ~d71.h19.m26 | ~d71.h19.m26 |
|      |                      | ~d71.h19 | ~d71.h19 |
|      |                      | ~d71 | ~d71 |
|      |                      | d71.h19.m26.s24..9d55 |  |
|      |                      | d71.h19.m26.s24 |  |
|      |                      | d71.h19.m26 |  |
|      |                      | d71.h19 |  |
|      |                      | d71 |  |
| @f   | loobean              | %.y, %.n (legacy y, n, Y, N) | %.y, %.n (legacy Y, N) |
| @if  | IPv4 address         | .195.198.143.90 | .195.198.143.90 |
| @is  | IPv6 address         | .0.0.0.0.0.1c.c3c6.8f5a | .0.0.0.0.0.1c.c3c6.8f5a |
| @p   | ship name            | ~sampel-palnet | ~sampel-palnet |
|      |                      | sampel-palnet  |  |
| @q   | phonemic base        | **not supported** | **not supported** |
| @rh  | half float (16b)     | .\~\~3.14, .~~-3.14 | .\~\~3.14, .~~-3.14 |
| @rs  | single float (32b)   | .3.14, .-3.14 | .3.14, .-3.14 |
| @rd  | double float (64b)   | \.\~3.14, .~-3.14 | \.\~3.14, .~-3.14 |
| @rq  | quad float (128b)    | .\~\~\~3.14, .~~~-3.14 | .\~\~\~3.14, .~~~-3.14 |
| @sb  | signed binary        | --0b10.0000 | --0b10.0000 |
|      |                      | -0b10.0000 | -0b10.0000 |
| @sd  | signed decimal       | --20, -20 | --20, -20 |
| @sv  | signed base32        | --0v201.4gvml.245kc | --0v201.4gvml.245kc |
|      |                      | -0v201.4gvml.245kc | -0v201.4gvml.245kc |
| @sw  | signed base64        | --0w2.04AfS.G8xqc | --0w2.04AfS.G8xqc |
|      |                      | -0w2.04AfS.G8xqc | -0w2.04AfS.G8xqc |
| @sx  | signed hexadecimal   | --0x2004.90fd | --0x2004.90fd |
|      |                      | -0x2004.90fd | -0x2004.90fd |
| @t   | UTF-8 text (cord)    | 'cord', 'cord\\\\'s' <sup>1</sup> | 'cord', 'cord\\\\'s' <sup>1</sup> |
| @ta  | ASCII text (knot)    | ~.foo-bar | ~.foo-bar |
| @tas | ASCII text (term)    | %foo-bar | %foo-bar |
| @ub  | unsigned binary      | 10.1011 | 10.1011 |
| @uc  | bitcoin address      | 0c1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa | 0c1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa |
|      |                      | 1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa <sup>2</sup> | 1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa <sup>2</sup> |
| @ud  | unsigned decimal     | 2.222 | 2.222 |
|      |                      | 2222 | 2222 |
| @uv  | unsigned base32      | 0v1f.ab3ck | 0v1f.ab3ck |
| @uw  | unsigned base64      | e2O.l4Xpm | **not supported** |
| @ux  | unsigned hexadecimal | 0x12.6401 | 0x12.6401 |

 <sup>1</sup> Example of embedding single quote in @t literal.

 <sup>2</sup> A bare address is `@uc` only when its checksum verifies, see Bitcoin Addresses.

Text-like atom literals use their Hoon aura notation: `@t` cords are written
in single quotes, `@ta` knots are written with `~.`, and `@tas` terms are
written with `%`. `INSERT`, `UPSERT`, and `UPDATE` reject `@ta` and `@tas`
atoms that do not satisfy Hoon's text sanity rules.

### Bitcoin Addresses

A `@uc` literal is a base58check bitcoin address, written with Hoon's `0c` prefix or bare, as wallets show it:

```
0c1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa
1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa
```

An address is 25 to 35 base58 characters that decode to 25 bytes: a version byte, a 20-byte hash, and a 4-byte checksum, the first 4 bytes of the double SHA-256 of the version byte and hash. The version byte must be one of:

| Version | Network | Address type | Leading character |
| :------ | :------ | :----------- | :---------------- |
| `0x00` | mainnet | P2PKH | `1` |
| `0x05` | mainnet | P2SH  | `3` |
| `0x6f` | testnet | P2PKH | `m` or `n` |
| `0xc4` | testnet | P2SH  | `2` |

* A `0c` literal that is not a valid address crashes the command: `invalid @uc address: 0c...`.
* A bare literal is an address only when it verifies. Otherwise it is not a `@uc`, and is read as any other literal or column name would be. A bare testnet address beginning with `m` or `n` is an address, not a column name.
* Bech32 (segwit) addresses, `bc1...` and `tb1...`, are not `@uc` and crash the command: `bech32 address is not @uc: bc1...`.

The `@uc` atom is the version byte and hash, as in Hoon. Results display the bare address. The default `@uc` is the all-zero address `1111111111111111111114oLvT2`.

`@uc` is not a number: it has no arithmetic or numeric functions and no bit width. Addresses compare by equality and order by atom, which groups them by version byte. A `@uc` column may be a primary or foreign key.

## Comments
Comment syntax in urQL differs from SQL comment syntax. urQL supports two types of comments, line comments and block comments. 

### Line Comments
```
:: two semicolons comment out the remainder of the line
```

```
CREATE DATABASE db1; :: the remainder of this line is a comment
```

### Block Comments
```
/* this is a block comment
block comments begin with the characters "/*"
these characters must be in columns one and two

block comments end with the characters "*/"
likewise these must be in columns one and two
*/
```

## Types
All data representations (nouns) of the Obelisk system are strongly typed.

### Column Types
The fundamental data element in Obelisk is an atom that is typed by an aura. Data cells, which are intersections of a `<relation>` row and column, are typed atoms.

Obelisk supports the following auras (see the __Literals__ section for representing the atomic types):

| Aura |         Description          |
| :--- |:---------------------------- |
| @c   | UTF-32                       |
| @da  | date                         |
| @dr  | timespan                     |
| @f   | loobean                      |
| @if  | IPv4 address                 |
| @is  | IPv6 address                 |
| @p   | ship name                    |
| @q   | phonemic base                |
| @rh  | half float (16b)             |
| @rs  | single float (32b)           |
| @rd  | double float (64b)           |
| @rq  | quad float (128b)            |
| @sb  | signed (low bit) binary      |
| @sd  | signed (low bit) decimal     |
| @sv  | signed (low bit) base32      |
| @sw  | signed (low bit) base64      |
| @sx  | signed (low bit) hexadecimal |
| @t   | UTF-8 text (cord)            |
| @ta  | ASCII text (knot, url safe)  |
| @tas | ASCII text (term)            |
| @ub  | unsigned binary              |
| @uc  | bitcoin address (base58check) |
| @ud  | unsigned decimal             |
| @uv  | unsigned base32              |
| @uw  | unsigned base64              |
| @ux  | unsigned hexadecimal         |

An integer aura (`@ub`, `@ud`, `@uv`, `@uw`, `@ux`, `@sb`, `@sd`, `@sv`, `@sw`, `@sx`) may take a bit-width letter `A` through `J`, for 2^0 through 2^9 bits: `@udD` is an 8-bit unsigned decimal (0 to 255), `@sdD` an 8-bit signed decimal (-128 to 127), `@uxF` a 32-bit unsigned hexadecimal.

| Letter | A | B | C | D | E | F | G | H | I | J |
| :----- | - | - | - | - | - | - | - | - | - | - |
| Bits   | 1 | 2 | 4 | 8 | 16 | 32 | 64 | 128 | 256 | 512 |

A sized aura and its unsized base are compatible: `INSERT`, `UPSERT`, and `UPDATE` take a literal of the base aura, predicates compare the two, and arithmetic or functions combining them produce the sized aura. Arithmetic or functions combining two widths, such as `@udD` and `@udE`, produce the larger width; `INSERT`, `UPSERT`, and `UPDATE` do not take a value of another width. A value that does not fit the width crashes the command: on `INSERT`, `UPSERT`, `UPDATE`, `ALTER COLUMN` of existing values, and on any arithmetic or function result. See Mixed Numeric Types in [Scalars](/docs/d/obelisk/reference/scalars#mixed-numeric-types) for combining numeric types.

Columns are typed by an aura and indexed by name.
```
<column-type> ::=
  <aura/name>
```

### Table Row and Table Types

All datasets in Obelisk are sets, meaning a given value for any typed element, `<row-type>`, only exists once. 

All tables originate from, or are derived from, user-defined tables created by the `CREATE TABLE` command.

A base-table (`<table>`) row has a default or cannonical type, which is the table's atomic aura-typed columns in a particluar fixed order.
```
<row-type> ::= list <aura>
```
Each user-defined table is typed by its `<row-type>`.
```
<table-type> ::= (list <row-type>)
```
A user-defined table's definition includes a unique primary row order, the primary key ordering, giving it `list column` type rather than `set column` type. Each key column orders by its aura, as `ORDER BY` does: text alphabetically, floating-point auras as floating-point numbers, signed auras as signed numbers, and other auras by atom value. This is not true for all `<relation>` instances, which are always sets, but may have no defined order (i.e. the order in which they appear as results is arbitrary).

Rows from `<view>`s, `<cte>`s, and output from `<query>`, or any other table<sup>2</sup> that is not a base-table, can only have an immutable row order if it is explicitly specified (i.e., the `SELECT` statement includes an `ORDER BY` clause). In general, these other tables have types that are unions of `<row-type>`s.

When the `<relation-type>` is a union of `<row-type>`s. There is a `<row-type>` representing the full width of the `SELECT` statement and as many sub-types as necessary to represent any selected unjoined outer `JOIN`s. 

Sub-types align their columns with matching columns in the all-column `<row-type>`, regardless of the SELECT clause's construction.

In general, `<relation>`s have the type:
```
<relation-type> ::= 
  (list <row-type>)
  | (set (<all-column-row-type> | <row-sub-type-1> | ... | <row-sub-type-n> ))
```

And since there is ordering involved in typing rows, `<row-type>` is technically not a set in the maths sense.

<sup>2</sup> Much RDBMS literature refers to all these initial, interim, and final data representations as _tables_. We reserve that term for what others refer to as _user-defined tables_.

### Api Types
All static types in the Obelisk API are defined in `sur/obelisk-ast.hoon`.

### Remarks

Even `<table>`s can be typed as sets, because a `SELECT` statement without an `ORDER BY` clause has an undefined row order.

Regardless of the presence of `ORDER BY`, any `<relation>` emitted by any step in a `<query>`, a CTE, or a `<view>` is a list of `<row-type>` in some (possibly arbitrary) order.

Ultimately, "set" is the most important concept because every `<relation>` will have one unique row value for any given sub-type of `<row-type>`.

## Time

In *urQL* time is both primary and fundamental. Every change of state, whether to a database's schema or content, is indexed by time. Thus every query is idempotent becasue each query is implicitly or explicitly associated with a particular state in the series.

The rules enforcing time primacy in the Obelisk database engine are simple. Each database has a most recent schema time and a most recent content time. Every subsequent state change, whether to schema or content must be subsequent to the latest of the two times. Normally the user never needs to concern himself with this requirement. The database engine just takes care of it because the default `<as-of>` for every statement is `NOW`, the host schema time carried in the Obelisk agent's `now.bowl`. *urQL* scripts default every statement in a script (sequence of statements) to `NOW`, so the time result of script execution is as if everything happened _all at once_ even though the statements executed sequentially. Users only need to be aware of this rule when applying `<as-of>` to override `NOW`. Violation of time constraints (or any other error) causes the entire script to fail. (Scripts are always atomic.)

The `CREATE DATABASE` command sets the first schema and content times to the database creation time.

The second, and last, rule is once you introduce a query returning results into a script, all subsequent statements must also be queries. No further schema or data changes are allowed.

Among the metadata returned by queries is the schema and content times (labelled `schema time` and `data time`) used by the engine to create the query results. The query has a de facto `<as-of>` of the latest of the two for each underlying table or view. That is what makes it idempotent. You need to specify this `<as-of>` to recreate the same query. By specifying `<as-of>` in a query the engine uses the schema and content in effect at that time to create the results.

Creating a new `NAMESPACE` or `TABLE` may be back-dated to anytime subsequent to the latest of schema time or content time. The same applies to `TRUNCATE TABLE` which is a special case of zeroing-out the content of a table.

WARNING: It is possible to future date `CREATE DATABASE`, `CREATE NAMESPACE`, `CREATE TABLE`, `ALTER TABLE`, or `TRUNCATE TABLE`. This will lock all schema and data updates in the database until that future time.

All other data manipulation commands -- `INSERT`, `UPDATE`, and `DELETE` -- change the content state in the current system time, `NOW`. Use `<as-of>` to apply the change to any prior version of the data, thus discarding subsequent content changes.
