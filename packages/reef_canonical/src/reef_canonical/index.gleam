//// The canonical index: a lightweight record of every canonical resource in an
//// installed package, so `resolve(url)` is a simple lookup instead of a
//// filesystem scan + JSON parse on every call.
////
//// MVP stores one `reef-index.json` per installed package (a JSON array of
//// entries). A future milestone can replace this with the SQLite index the
//// Rust canonical-manager uses.

import gleam/dynamic/decode
import gleam/json
import gleam/list
import gleam/option.{type Option}
import gleam/string

/// One indexed resource: its canonical URL plus enough metadata to locate and
/// describe it.
pub type IndexEntry {
  IndexEntry(
    url: String,
    resource_type: String,
    id: Option(String),
    version: Option(String),
    /// Path to the resource file, relative to the package's `package/` dir.
    file: String,
  )
}

pub const index_filename = "reef-index.json"

/// Encode a list of entries to JSON text.
pub fn to_json(entries: List(IndexEntry)) -> String {
  entries
  |> json.array(fn(e) {
    json.object([
      #("url", json.string(e.url)),
      #("resourceType", json.string(e.resource_type)),
      #("id", json_nullable_string(e.id)),
      #("version", json_nullable_string(e.version)),
      #("file", json.string(e.file)),
    ])
  })
  |> json.to_string
}

/// Parse index JSON text back into entries.
pub fn from_json(text: String) -> Result(List(IndexEntry), json.DecodeError) {
  json.parse(text, decode.list(entry_decoder()))
}

fn entry_decoder() -> decode.Decoder(IndexEntry) {
  use url <- decode.field("url", decode.string)
  use resource_type <- decode.field("resourceType", decode.string)
  use id <- decode.optional_field(
    "id",
    option.None,
    decode.optional(decode.string),
  )
  use version <- decode.optional_field(
    "version",
    option.None,
    decode.optional(decode.string),
  )
  use file <- decode.field("file", decode.string)
  decode.success(IndexEntry(url, resource_type, id, version, file))
}

/// Find the first entry whose canonical URL matches, ignoring any `|version`
/// suffix on the query.
pub fn find(
  entries: List(IndexEntry),
  canonical_url: String,
) -> Option(IndexEntry) {
  let #(base, _version) = split_version(canonical_url)
  list.find(entries, fn(e) { e.url == base })
  |> option.from_result
}

/// Split a canonical reference `url|version` into `#(url, Some(version))`.
pub fn split_version(reference: String) -> #(String, Option(String)) {
  case string.split_once(reference, "|") {
    Ok(#(url, version)) -> #(url, option.Some(version))
    Error(_) -> #(reference, option.None)
  }
}

fn json_nullable_string(value: Option(String)) -> json.Json {
  case value {
    option.Some(s) -> json.string(s)
    option.None -> json.null()
  }
}
