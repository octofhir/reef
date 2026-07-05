# reef — FHIR toolkit on Gleam

**Repo:** `octofhir/reef` · **Binary:** `reef` · **Runtime:** Gleam 1.17 (BEAM + JS targets)

Reconception of `fhirpath-gleam` (FHIRPath parser/evaluator) into a full **FHIR
toolkit** — FHIRPath, validation, package management, codegen, FSH/CQL, SQL-on-FHIR
— reaching **command parity with [reason-healthcare/rh](https://github.com/reason-healthcare/rh)**
(Rust FHIR toolkit), built as a **local monorepo** (path deps, no hex publish).

**Our edge over rh:** every rh command maps to a battle-tested `octofhir/` Rust sibling
we port from directly (spec-correct + fast), and we ship features rh lacks
(SQL-on-FHIR, UCUM). `reef_fhirpath` is lib #1.

### rh parity map (command → reef package → Rust ref)

| rh command | reef package | Rust ref (port source) |
|---|---|---|
| `fhirpath eval/repl` | `reef_fhirpath` **(#1)** | `fhirpath-rs` |
| `download` / `package *` | `reef_canonical` | `canonical-manager` |
| `validate resource` | `reef_schema` | `fhirschema` + `maki` |
| `snapshot generate` | `reef_schema` | `fhirschema` |
| `fsh compile` | `reef_fsh` | `sushi` + `maki` |
| `cql compile` | `reef_cql` | `cql-rs` |
| R4/R5 types, `codegen` | `reef_fhir` (generated) | `inkgen` — add Gleam backend to its `PackageIr` |
| `vcl translate` | `reef_vcl` | — (only true gap, write new) |
| — (beyond rh) | `reef_sof` | `sof` (SQL-on-FHIR) |
| — (beyond rh) | terminology/units | `ucum-rs`, `term-squid` |

Output formats to match rh: `--format human|json|ndjson`.

---

## Monorepo layout

Gleam has no cargo-workspace. Monorepo = many independent packages wired by **path
dependencies**; a root `justfile` builds/tests each. No `gleam publish`.

```
reef/                          # repo root (octofhir/reef)
├── packages/                  # library packages
│   ├── reef_fhirpath/         # tokenizer, parser, ast, evaluator, value, context
│   │   ├── gleam.toml
│   │   └── src/reef_fhirpath/{tokenizer,parser,ast,evaluator,value,context,error}.gleam
│   ├── reef_fhir/             # FHIR JSON model, navigation, resource helpers
│   ├── reef_canonical/        # port of canonical-manager (pkg mgmt, URL resolve)  [M2+]
│   └── reef_schema/           # port of fhirschema (validation)                    [M3+]
├── apps/
│   └── reef_cli/              # the `reef` binary — FHIR toolkit CLI
│       ├── gleam.toml         # reef_fhirpath = { path = "../../packages/reef_fhirpath" }
│       └── src/reef_cli.gleam
├── test-cases/                # shared FHIRPath fixtures (existing JSON)
├── justfile                   # loops packages: build/test/format/check
├── .github/workflows/ci.yml
├── PLAN.md
└── README.md
```

Package/module naming: Gleam requires lowercase snake. Modules namespaced by package
root → `import reef_fhirpath/parser`. CLI: `import reef_fhirpath` from `reef_cli`.

---

## M1 — Monorepo skeleton (this milestone)

No new features. Restructure + rename + CI. Existing parser/evaluator keeps working.

### Phase 0 — rename
1. Delete stale `libs/` stubs + already-git-deleted `*_PLAN.md`, `*_SUMMARY.md`.
2. Rename GitHub repo `octofhir/fhirpath-gleam` → `octofhir/reef` (`gh repo rename`).
3. Rename local dir `fhirpath-gleam` → `reef`; update git remote URL.

### Phase 1 — split into packages
4. Create `packages/reef_fhirpath/` — move core modules from `src/`:
   `tokenizer token parser ast evaluator value context error navigation indexing fhirpath`.
   New `gleam.toml` (name `reef_fhirpath`, deps `gleam_stdlib`, `gleam_json`).
5. Create `packages/reef_fhir/` — move `fhir_json.gleam` + FHIR-model concerns here;
   `reef_fhirpath` path-deps `reef_fhir` for resource navigation.
6. Create `apps/reef_cli/` — move `cli.gleam` → `src/reef_cli.gleam`; path-dep
   `reef_fhirpath`. Binary entry `main`.
7. Rewrite all `import` paths for new module namespaces.
8. Move `test/` + `test-cases/` to owning packages (parser/eval tests →
   `reef_fhirpath/test`; keep shared fixtures at root `test-cases/`).

### Phase 2 — tooling
9. Root `justfile`: `build`, `test`, `check`, `format`, `ci` — each loops
   `packages/* apps/*` running `gleam` per package.
10. `.github/workflows/ci.yml`: matrix over packages, `gleam format --check`, `gleam test`.
11. Rewrite `README.md`: reef = FHIR toolkit CLI on Gleam; quick-start; layout; roadmap.

### Phase 3 — CLI surface (spec + wire existing eval only)
12. Design command tree (stub unimplemented, doc in README):
    - `reef fhirpath '<expr>' [FILE|-]` — eval FHIRPath over JSON (stdin/file). **wire now**
    - `reef parse '<expr>' [--ast|--tokens]` — inspect. **wire now**
    - `reef fmt <expr>` — canonical FHIRPath format. **later**
    - `reef validate`, `reef schema`, `reef canonical`, `reef convert` — **M2+ stubs**
13. `just build` green, `reef fhirpath` runs end-to-end vs `test-cases/`.

**M1 done when:** repo is `octofhir/reef`, multi-package monorepo builds+tests green in
CI, `reef fhirpath '<expr>' file.json` works from the CLI.

---

## Roadmap (post-M1)

- **M2 — Model + canonical.** _In progress._
  - ☑ **Gleam backend for `inkgen`** (`crates/inkgen-gleam`, branch
    `feat/gleam-backend`) — pure fn over `PackageIr`, emits Gleam records.
  - ☑ `reef_fhir` **R4** types generated (658 types, `src/reef_fhir/r4.gleam`).
  - ☑ `reef_canonical` MVP — install (tarball-direct), extract, index, resolve;
    `reef canonical install|list|resolve` + `download`/`resolve` aliases.
  - ☐ R4B/R5 generation; JSON encoders/decoders for `reef_fhir`.
  - ☑ `install <pkg> latest` — version resolution via npm `dist-tags.latest`.
  - ☑ Semver-range resolution (`^1.2`, `~1.2.3`, `>=4.0.0`, `1.2.x`, `*`) via a
    `semver` module + version-list fetch.
  - ☑ Transitive dependency install (`install <pkg> --deps`) — reads each
    package's `package.json` deps and installs the tree (dedup, best-effort).
  - ☑ Lockfile (`--lock` writes `reef.lock`, `restore` reinstalls exact
    versions) and `remove` command.
  - ☐ Deepen `reef_canonical` further: npm-tarball + packages2 registry
    protocols, `search`, SQLite index, CAS storage.
  - ☑ **`reef_ucum`** — our own UCUM engine (ideas from `octofhir/ucum-rs`).
    Gleam codegen registry from `ucum-essence.xml` (24 prefixes, 7 base, 305
    units) + parser + canonical evaluator (memoized) + commensurability +
    conversion incl. special units (temperature/log/dB/pH/prism-dioptre) +
    unit arithmetic + search/display. Official suite: **validation 520/530,
    conversion 26/31**. Bench ~3–6× the Rust engine on BEAM. Backs FHIRPath
    quantity comparison (`4 'g' = 4000 'mg'`).
  - ☐ `reef_ucum` polish: decimal precision (last 5 sig-fig conversions),
    fuzzy search, full display-name composition; quantity multiply/divide in
    FHIRPath producing derived-unit quantities.
- **M3 — Validation.** `reef_schema` — our own **FHIRSchema** (ideas from
  `octofhir/fhirschema`). _In progress._
  - ☑ Convert a StructureDefinition `snapshot` into a **nested** FHIRSchema:
    BackboneElements own their children (`elements` tree), `value[x]` choices
    expand into a parent (`choices`) + typed children (`valueString`…),
    cardinality/binding/pattern/constraints attached per node.
  - ☑ Recursive validation at every depth: resourceType, required elements
    (incl. choice groups), cardinality (0..1 vs array), primitive types,
    choice typed fields, `pattern[x]`/`fixed[x]` values, unknown elements
    (warnings). Named complex types (HumanName, …) validated by recursing
    through a `Resolver`. `reef validate resource.json` wires the resolver to
    `reef_canonical` (verified end-to-end vs R4 core).
  - ☑ FHIRPath invariant (constraint) evaluation via `reef_fhirpath`
    (conservative: flag only explicit `false`, skip unsupported/errored).
  - ☑ FHIR primitive format/range validation (regex for
    code/id/oid/uuid/base64/date/dateTime/instant/time, 32-bit integer
    ranges, calendar-date validity) + structured error codes (`FS1xxx`,
    mirroring `octofhir/fhirschema`'s `FhirSchemaErrorCode`).
  - ☑ `reef validate <res> --profile <url>` — validate against a named
    profile SD (resolved via `reef_canonical`).
  - ☑ Primitive-extension siblings (`_field`): must reference a primitive
    sibling, mirror its array-ness, each entry a FHIR Element object
    (`id`/`extension` only, non-empty per ele-1). Codes FS1001/1003/1004/1006.
  - ☑ Reference structural validation — a `Reference`-typed element must be an
    object with at least one of `reference`/`identifier`/`display`.
  - ☑ Slicing — the converter groups `sliceName` members (by element `id`) into
    a `Slicing` per array element, assembling each slice's discriminator match
    pattern (`value`/`pattern` discriminators) from descendant fixed/pattern
    values. The validator classifies items, enforces closed/openAtEnd rules and
    per-slice cardinality (FS1007/1008/1009). Undecidable slices are skipped to
    avoid false positives.
  - ☐ Value-set binding checks (terminology), snapshot generation from
    differential + base, `exists`/`type`/`profile` discriminators.
- **M4 — FHIRPath completeness.** Drive `reef_fhirpath` to full spec vs `fhirpath-rs`
  conformance + `fhir-test-cases`, matching feature coverage and staying close on
  perf (parser may be rewritten — Pratt not required). Terminology fns via
  `ucum-rs` port.
  - ☑ Binary/unary operators (arithmetic, comparison, equality, 3-valued logic,
    membership, unary) — `operators.gleam`.
  - ☑ `|` union operator (tokenizer + AST + evaluator).
  - ☑ **Method-call focus refactor.** `focus.name(args)` now parses to a
    `MethodCall(focus, name, args)` node (previously the parser dropped the
    focus); functions are implemented in the evaluator with access to
    `evaluate`, so lambda args run per focus item with `$this` bound.
  - ☑ Core functions: `empty`, `exists([criteria])`, `count`, `first`, `last`,
    `tail`, `single`, `distinct`, `isDistinct`, `skip`, `take`, `not`,
    `where`, `select`, `all`.
  - ☑ String fns: `length`, `upper`, `lower`, `toChars`, `startsWith`,
    `endsWith`, `contains`, `matches`, `indexOf`, `replace`, `substring`.
  - ☑ Math fns: `abs`, `ceiling`, `floor`, `round`, `sqrt`, `power`.
  - ☑ Conversions: `toInteger`, `toDecimal`, `toString`, `toBoolean`,
    `convertsToInteger/Decimal/String/Boolean`.
  - ☑ Collection fns: `combine`, `intersect`, `exclude`, `subsetOf`,
    `supersetOf`, `allTrue`, `anyTrue`, `allFalse`, `anyFalse`.
  - ☑ `iif(condition, then [, else])`.
  - ☑ `is`/`as` type operators.
  - ☐ More functions toward fhirpath-rs parity: `repeat`, `aggregate`,
    `ofType`, `children`/`descendants`, `trim`/`split`/`join`,
    `toChars` variants, date/time arithmetic + `today()`/`now()`.
  - ☑ Conformance harness (`just conformance` over `test-cases/*.json`).
    **Currently 864/1103 (78%) runnable pass.** Landed via it: `@` date/time
    literals, `N.method()` tokenizing, `//`+`/* */` comments, ~55 functions
    (string/math/conversion/collection/date-component/tree/`type`/`sort`/
    date-conversions/`ofType`/`today`/`now`), `~`/`!~` equivalence, `&` concat,
    `%`-variables + `defineVariable`, precision-aware date/time comparison.
    Remaining big buckets need engines: quantity + UCUM unit conversion
    (`ucum-rs` port), decimal boundary/precision fns, terminology/reference
    resolution (`conformsTo`/`resolve`/`extension`).
  - ☐ Raise conformance: date component fns (`yearOf`/`monthOf`/`dayOf`/…),
    `children`/`descendants`, `repeat`, `aggregate`, `%`-variables +
    `defineVariable`, quantities/UCUM, date arithmetic + `today()`/`now()`.
  - ☐ Benchmark vs fhirpath-rs.
- **M5 — Toolkit breadth.** `reef convert` (json↔xml), bundle ops, diff, `reef sof`
  (SQL-on-FHIR view runner, ref `sof/`), interactive REPL.

---

## Open decisions

- **Target:** BEAM-only vs BEAM+JS. JS target → npm-distributable CLI + browser fhirpath.
  Recommend keep both green from M1 (cheap now, costly to retrofit).
- **Model source:** hand-write `reef_fhir` vs generate via **inkgen Gleam backend**.
  Recommend hand-write minimal navigation in M1; build inkgen Gleam backend in M2 for
  full R4/R5 breadth (reuses inkgen's FHIR semantics, only Gleam emit is new).
