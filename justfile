# reef — FHIR toolkit monorepo. Gleam has no workspace, so each recipe
# loops the member packages (packages/* + apps/*) and runs gleam per package.

members := "packages/reef_fhirpath packages/reef_canonical packages/reef_fhir packages/reef_ucum packages/reef_schema apps/reef_cli"

# List recipes
default:
    @just --list

# Build every package
build:
    #!/usr/bin/env bash
    set -euo pipefail
    for p in {{members}}; do echo "== build $p =="; (cd "$p" && gleam build); done

# Test every package
test:
    #!/usr/bin/env bash
    set -euo pipefail
    for p in {{members}}; do echo "== test $p =="; (cd "$p" && gleam test); done

# Type-check every package
check:
    #!/usr/bin/env bash
    set -euo pipefail
    for p in {{members}}; do echo "== check $p =="; (cd "$p" && gleam check); done

# Verify formatting across every package
format-check:
    #!/usr/bin/env bash
    set -euo pipefail
    for p in {{members}}; do echo "== format-check $p =="; (cd "$p" && gleam format --check src test); done

# Apply formatting across every package
format:
    #!/usr/bin/env bash
    set -euo pipefail
    for p in {{members}}; do (cd "$p" && gleam format src test); done

# Run the reef CLI. NOTE: just forwards args unquoted, so expressions with shell
# metachars like () must be run directly:  cd apps/reef_cli && gleam run -- ...
run *ARGS:
    cd apps/reef_cli && gleam run -- {{ARGS}}

# Full CI gate
ci: format-check check test build

# Run the FHIRPath conformance suite (test-cases/) and print a pass-rate
conformance:
    cd apps/reef_cli && gleam run -- conformance

# Run the UCUM conformance suite (official UcumFunctionalTests.xml)
ucum-conformance:
    cd packages/reef_ucum && gleam run -m ucum_conformance

# Micro-benchmark the UCUM engine (parse / analyse / convert throughput)
ucum-bench:
    cd packages/reef_ucum && gleam run -m ucum_bench

# Remove all build artifacts
clean:
    #!/usr/bin/env bash
    for p in {{members}}; do rm -rf "$p/build"; done
