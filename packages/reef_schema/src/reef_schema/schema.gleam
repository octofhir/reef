//// A compact validation schema distilled from a FHIR StructureDefinition: the
//// resource type plus the constraints on each element (cardinality + types).
//// Built from the SD `snapshot.element` list.

import gleam/dynamic/decode
import gleam/json
import gleam/list
import gleam/string

pub type Cardinality {
  Bounded(Int)
  Unbounded
}

pub type Element {
  Element(path: String, min: Int, max: Cardinality, types: List(String))
}

pub type Schema {
  Schema(type_name: String, url: String, kind: String, elements: List(Element))
}

/// Parse a StructureDefinition JSON string into a schema.
pub fn parse(sd_json: String) -> Result(Schema, String) {
  case json.parse(sd_json, sd_decoder()) {
    Ok(s) -> Ok(s)
    Error(_) -> Error("not a valid StructureDefinition")
  }
}

/// The immediate child elements of the resource root (path `Type.field`), i.e.
/// the top-level fields to validate. Deeper (backbone) paths are ignored here.
pub fn top_level(schema: Schema) -> List(Element) {
  schema.elements
  |> list.filter(fn(e) { dot_count(e.path) == 1 })
}

/// The last path segment of an element, e.g. `Patient.active` -> `active`.
pub fn field_name(path: String) -> String {
  case list.last(string.split(path, ".")) {
    Ok(name) -> name
    Error(_) -> path
  }
}

fn dot_count(path: String) -> Int {
  string.split(path, ".") |> list.length |> fn(n) { n - 1 }
}

// --- decoders ---

fn sd_decoder() -> decode.Decoder(Schema) {
  use type_name <- decode.field("type", decode.string)
  use url <- decode.optional_field("url", "", decode.string)
  use kind <- decode.optional_field("kind", "", decode.string)
  use elements <- decode.optional_field(
    "snapshot",
    [],
    decode.at(["element"], decode.list(element_decoder())),
  )
  decode.success(Schema(type_name, url, kind, elements))
}

fn element_decoder() -> decode.Decoder(Element) {
  use path <- decode.field("path", decode.string)
  use min <- decode.optional_field("min", 0, decode.int)
  use max <- decode.optional_field("max", "*", decode.string)
  use types <- decode.optional_field(
    "type",
    [],
    decode.list(type_code_decoder()),
  )
  decode.success(Element(path, min, parse_max(max), types))
}

fn type_code_decoder() -> decode.Decoder(String) {
  use code <- decode.field("code", decode.string)
  decode.success(code)
}

fn parse_max(max: String) -> Cardinality {
  case max {
    "*" -> Unbounded
    other ->
      case int_parse(other) {
        Ok(n) -> Bounded(n)
        Error(_) -> Unbounded
      }
  }
}

@external(erlang, "erlang", "binary_to_integer")
fn erl_to_int(s: String) -> Int

fn int_parse(s: String) -> Result(Int, Nil) {
  case is_all_digits(s) {
    True -> Ok(erl_to_int(s))
    False -> Error(Nil)
  }
}

fn is_all_digits(s: String) -> Bool {
  case s {
    "" -> False
    _ -> string.to_graphemes(s) |> list.all(is_digit)
  }
}

fn is_digit(c: String) -> Bool {
  case c {
    "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" -> True
    _ -> False
  }
}
