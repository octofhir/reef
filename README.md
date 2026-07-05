# reef

**A FHIR toolkit for HL7® FHIR®, built in Gleam.**

`reef` aims to be a modern, dependency-light FHIR toolkit — evaluate FHIRPath,
validate resources, manage packages, generate types, compile FSH/CQL — reaching
command parity with [reason-healthcare/rh](https://github.com/reason-healthcare/rh),
but ported from the battle-tested `octofhir/*` Rust implementations and running on
the BEAM (and, later, JS).

> Status: **early**. Working today: FHIRPath (`reef_fhirpath` — parser +
> evaluator, ~78% of the official conformance suite, backed by a real UCUM
> engine), a FHIR package manager (`reef_canonical` — install/resolve),
> generated R4 model types (`reef_fhir`, 658 types), and a UCUM engine
> (`reef_ucum` — parse/compare/convert units). The rest of the toolkit is on
> the roadmap. See [PLAN.md](PLAN.md).

## Layout

This is a local monorepo. Gleam has no workspace concept, so each package is an
independent Gleam project wired together with **path dependencies**; the root
`justfile` builds/tests them together. Nothing is published to Hex.

```
reef/
├── packages/
│   ├── reef_fhirpath/   # tokenizer, parser, evaluator — the FHIRPath core (lib #1)
│   ├── reef_canonical/  # FHIR package manager — install, index, resolve
│   ├── reef_fhir/       # generated FHIR R4 model types (inkgen Gleam backend)
│   └── reef_ucum/       # UCUM engine — parse, canonicalize, compare, convert units
├── apps/
│   └── reef_cli/        # the `reef` binary
├── test-cases/          # shared FHIRPath fixtures
├── justfile             # build/test/format across all packages
└── PLAN.md              # milestones + rh-parity map
```

## Quick start

```bash
# per-package (Gleam native)
cd packages/reef_fhirpath && gleam test

# or across the whole monorepo (needs `just`)
just build
just test

# run the CLI  (full guide: docs/cli.md)
just run -- parse "Patient.name.given"        # show AST
just run -- parse --tokens "1 + 2 * 3"        # show tokens
just run -- fhirpath "name.given" patient.json # evaluate over a FHIR resource

# FHIR packages (installs into ~/.fhir/packages)
just run -- canonical install hl7.fhir.uv.tools 0.4.0
just run -- canonical list
just run -- resolve "http://hl7.org/fhir/tools/ImplementationGuide/hl7.fhir.uv.tools"
```

## Roadmap

FHIRPath is lib #1. Each subsequent capability is ported from an existing
`octofhir/*` Rust project — see the full milestone plan and command→package→ref
mapping in [PLAN.md](PLAN.md).

| Capability        | reef package     | Rust reference          |
| ----------------- | ---------------- | ----------------------- |
| FHIRPath          | `reef_fhirpath`  | `fhirpath-rs`           |
| Package mgmt      | `reef_canonical` | `canonical-manager`     |
| Validation        | `reef_schema`    | `fhirschema` + `maki`   |
| R4/R5 model + gen | `reef_fhir`      | `inkgen` (Gleam backend)|
| FSH compile       | `reef_fsh`       | `sushi` + `maki`        |
| CQL compile       | `reef_cql`       | `cql-rs`                |
| SQL-on-FHIR       | `reef_sof`       | `sof`                   |

## License

Apache-2.0.
