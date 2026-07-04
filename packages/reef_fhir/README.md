# reef_fhir

Generated FHIR model types for Gleam — part of the [reef](../../README.md) FHIR
toolkit.

Types live in versioned modules:

- `reef_fhir/r4` — FHIR R4 (`hl7.fhir.r4.core@4.0.1`), 658 types.

```gleam
import reef_fhir/r4

let patient = r4.Patient(active: option.Some(True), ..)
```

## How these are generated

The `.gleam` type modules are **generated, not hand-written** — emitted by the
Gleam backend of [`octofhir/inkgen`](https://github.com/octofhir/inkgen) from a
resolved `PackageIr`. Do not edit them; regenerate instead.

```sh
# from the inkgen checkout (branch feat/gleam-backend until merged)
cargo run -p inkgen-cli -- generate gleam --output /tmp/reef-gen
cp /tmp/reef-gen/fhir.gleam \
   <reef>/packages/reef_fhir/src/reef_fhir/r4.gleam
# normalise so `gleam format --check` (CI) passes
cd <reef>/packages/reef_fhir && gleam format src
```

The package to generate is configured in inkgen's `inkgen.toml`.

## MVP scope / known gaps

- Only R4 so far; R4B and R5 are on the roadmap (M2).
- Backbone/inline elements collapse to the generic `BackboneElement` type.
- Fields whose FHIR type is expressed via a `System.*` code (e.g. `Resource.id`)
  fall back to `Dynamic` rather than a native primitive.
- Types only — JSON encoders/decoders are not generated yet.
