//// JSON string -> FhirValue decoding, so FHIRPath can be evaluated against real
//// FHIR resources loaded from disk or stdin. This is a structural decode (JSON
//// shape -> FhirValue union); typed FHIR model decoding arrives later with the
//// generated `reef_fhir` package.

import gleam/dynamic/decode.{type Decoder}
import gleam/json
import gleam/result
import reef_fhirpath/value.{type FhirValue}

/// Parse a JSON string into a FhirValue tree.
pub fn parse(input: String) -> Result(FhirValue, String) {
  json.parse(input, decoder())
  |> result.map_error(fn(_) { "invalid JSON" })
}

/// A decoder from arbitrary JSON into a FhirValue tree, for callers that need to
/// decode an embedded resource (e.g. an inline test input) rather than a string.
pub fn value_decoder() -> Decoder(FhirValue) {
  decoder()
}

fn decoder() -> Decoder(FhirValue) {
  decode.recursive(fn() {
    decode.one_of(decode.bool |> decode.map(value.Boolean), [
      decode.int |> decode.map(value.Integer),
      decode.float |> decode.map(value.Decimal),
      decode.string |> decode.map(value.String),
      decode.list(decoder()) |> decode.map(value.Array),
      decode.dict(decode.string, decoder()) |> decode.map(value.Object),
    ])
  })
}
