//// A simple lockfile: the exact name@version of every package a
//// dependency-tree install resolved, so the same set can be reinstalled
//// reproducibly. JSON array of `{ "name", "version" }`.

import gleam/dynamic/decode
import gleam/json
import gleam/list

pub type LockEntry {
  LockEntry(name: String, version: String)
}

pub const filename = "reef.lock"

pub fn to_json(entries: List(LockEntry)) -> String {
  entries
  |> json.array(fn(e) {
    json.object([
      #("name", json.string(e.name)),
      #("version", json.string(e.version)),
    ])
  })
  |> json.to_string
}

pub fn from_json(text: String) -> Result(List(LockEntry), json.DecodeError) {
  json.parse(text, decode.list(entry_decoder()))
}

fn entry_decoder() -> decode.Decoder(LockEntry) {
  use name <- decode.field("name", decode.string)
  use version <- decode.field("version", decode.string)
  decode.success(LockEntry(name, version))
}

/// Convert lock entries to install specs (name, exact-version).
pub fn to_specs(entries: List(LockEntry)) -> List(#(String, String)) {
  list.map(entries, fn(e) { #(e.name, e.version) })
}
