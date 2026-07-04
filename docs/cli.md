# reef CLI — getting started

`reef` is a FHIR toolkit CLI built in Gleam. This guide gets you from zero to
running commands. No prior Gleam knowledge needed.

- [Install prerequisites](#1-install-prerequisites)
- [Get the code & build](#2-get-the-code--build)
- [How to run reef](#3-how-to-run-reef)
- [Commands](#4-commands)
  - [fhirpath — evaluate a FHIRPath expression](#fhirpath--evaluate-a-fhirpath-expression)
  - [parse — inspect a FHIRPath expression](#parse--inspect-a-fhirpath-expression)
  - [canonical install — download a FHIR package](#canonical-install--download-a-fhir-package)
  - [canonical list — list installed packages](#canonical-list--list-installed-packages)
  - [resolve — look up a canonical URL](#resolve--look-up-a-canonical-url)
- [Troubleshooting](#5-troubleshooting)

---

## 1. Install prerequisites

reef runs on the BEAM (Erlang VM). You need:

| Tool | Why | Install (macOS) | Install (Linux) |
|------|-----|-----------------|-----------------|
| **Erlang/OTP** ≥ 27 | runtime | `brew install erlang` | `apt install erlang` |
| **Gleam** ≥ 1.17 | compiler | `brew install gleam` | [gleam.run/getting-started](https://gleam.run/getting-started/installing/) |
| **just** (optional) | task runner | `brew install just` | `apt install just` |

Check they're on your PATH:

```bash
erl -version     # Erlang
gleam --version  # gleam 1.17.0 or newer
just --version   # optional
```

## 2. Get the code & build

```bash
git clone https://github.com/octofhir/reef.git
cd reef
just build       # builds every package in the monorepo
just test        # optional: run the test suite
```

No `just`? Build the CLI directly:

```bash
cd apps/reef_cli && gleam build
```

## 3. How to run reef

There is no installed `reef` binary yet — you run it through Gleam. Two ways:

**With `just`** (from the repo root):

```bash
just run -- <command> [args]
```

**Directly** (from `apps/reef_cli/`):

```bash
cd apps/reef_cli
gleam run -- <command> [args]
```

> ⚠️ **Quoting:** `just run` forwards args unquoted, so expressions containing
> shell metacharacters like `()`, `[]`, `|`, `*` will break. For those, use the
> direct `gleam run --` form from `apps/reef_cli/`.

See every command:

```bash
just run -- help
```

## 4. Commands

### `fhirpath` — evaluate a FHIRPath expression

Run a [FHIRPath](https://hl7.org/fhirpath/) expression against a FHIR resource.

```bash
reef fhirpath <expression> <file.json>     # over a file
reef fhirpath <expression> --data '<json>' # over an inline JSON string
```

Inline example:

```bash
cd apps/reef_cli
gleam run -- fhirpath "Patient.name.given" \
  --data '{"resourceType":"Patient","name":[{"given":["Alex","A"]},{"given":["Al"]}]}'
```

Output — one item per line (FHIRPath collections are flat):

```
Alex
A
Al
```

Over a file — write a resource, then evaluate it:

```bash
cat > /tmp/patient.json <<'JSON'
{"resourceType":"Patient","birthDate":"1990-01-01","name":[{"given":["Alex"]}]}
JSON
gleam run -- fhirpath "Patient.birthDate" /tmp/patient.json
# -> 1990-01-01
```

More examples:

```bash
gleam run -- fhirpath "2 + 3 * 4" --data '{}'                 # -> 14
gleam run -- fhirpath "7 / 2" --data '{}'                     # -> 3.5
gleam run -- fhirpath "true and false" --data '{}'            # -> false
gleam run -- fhirpath "'Al' in name.given" --data '{"name":[{"given":["Al"]}]}'  # -> true

# functions, including where/select lambdas and chaining
P='{"name":[{"use":"official","given":["Al","Bo"]},{"use":"nick","given":["Ali"]}]}'
gleam run -- fhirpath "name.count()" --data "$P"                        # -> 2
gleam run -- fhirpath "name.where(use = 'official').given" --data "$P"  # -> Al, Bo
gleam run -- fhirpath "name.select(use)" --data "$P"                    # -> official, nick
gleam run -- fhirpath "name.given.distinct().count()" --data "$P"      # -> 3
```

Notes:
- A leading resource type is optional: `Patient.name` and `name` are equivalent
  when the input is a Patient.
- Operators work: arithmetic (`+ - * / div mod`), comparison (`< <= > >=`),
  equality (`= !=`), boolean logic (`and or xor implies`), union (`|`),
  membership (`in`, `contains`), and unary `-`/`not`.
- Collection functions: `empty`, `exists([criteria])`, `count`, `first`,
  `last`, `tail`, `single`, `distinct`, `isDistinct`, `skip`, `take`, `not`,
  and the lambda functions `where`, `select`, `all`.
- String functions: `length`, `upper`, `lower`, `toChars`, `startsWith`,
  `endsWith`, `contains`, `matches`, `indexOf`, `replace`, `substring`.
- Math functions: `abs`, `ceiling`, `floor`, `round`, `sqrt`, `power`.
- Conversions: `toInteger`, `toDecimal`, `toString`, `toBoolean`,
  `convertsToInteger`/`Decimal`/`String`/`Boolean`.
- Collection functions: `combine`, `intersect`, `exclude`, `subsetOf`,
  `supersetOf`, `allTrue`, `anyTrue`, `allFalse`, `anyFalse`.
- `iif(condition, then [, else])` and the `is`/`as` type operators.
- Not yet supported: `repeat`, `aggregate`, `ofType`, `children`/`descendants`,
  date/time arithmetic and `today()`/`now()` — roadmap M4.

### `parse` — inspect a FHIRPath expression

See how an expression is parsed, without evaluating it.

```bash
reef parse <expression>            # show the AST
reef parse --tokens <expression>   # show the token stream
```

```bash
just run -- parse "Patient.name.given"
just run -- parse --tokens "a.b.c"
```

### `canonical install` — download a FHIR package

Download a FHIR package (an npm-style `.tgz`) from the registry into your local
FHIR cache at `~/.fhir/packages/`, then index every canonical resource in it.

```bash
reef canonical install <name> <version>
reef canonical install <name>             # newest version (dist-tags.latest)
reef canonical install <name> latest      # same, explicit
reef download <name> [version]            # alias
```

```bash
cd apps/reef_cli
gleam run -- canonical install hl7.fhir.uv.tools 0.4.0
gleam run -- canonical install hl7.fhir.uv.tools        # -> resolves to latest
```

Output:

```
Installing hl7.fhir.uv.tools@0.4.0 …
Installed hl7.fhir.uv.tools@0.4.0 — 93 canonical resources indexed
```

The cache is the community-standard `~/.fhir/packages/` location, so packages
installed by reef are visible to SUSHI / IG Publisher and vice versa.

### `canonical list` — list installed packages

```bash
reef canonical list
```

Lists every package directory under `~/.fhir/packages/` that contains a real
`package/package.json` (lock files and stray artifacts are ignored).

### `resolve` — look up a canonical URL

Resolve a canonical URL to the resource that defines it, across all installed
packages. Prints the resource JSON.

```bash
reef canonical resolve <url>
reef resolve <url>                        # alias
```

```bash
gleam run -- resolve "http://hl7.org/fhir/tools/ImplementationGuide/hl7.fhir.uv.tools"
```

A version suffix is accepted and matched by base URL: `…/Patient|4.0.1`.

## 5. Troubleshooting

| Symptom | Fix |
|---------|-----|
| `command not found: gleam` | Install Gleam (step 1) and reopen your shell. |
| `fhirpath` prints nothing | The collection was empty — the path matched no elements. Check the resource shape with `reef parse`. |
| `Parse error … "\|"` | The `\|` union operator isn't supported yet (roadmap M4). |
| `canonical install` fails with a network error | Check connectivity to `https://packages.fhir.org`; retry. |
| `resolve` says `no packages installed` | Install a package first with `canonical install`. |
| Expression with `()`/`[]` misbehaves under `just run` | Use the direct `gleam run --` form from `apps/reef_cli/`. |

---

Roadmap commands (`validate`, `fsh`, `cql`, `sof`) print a not-yet-implemented
notice — see [PLAN.md](../PLAN.md).
