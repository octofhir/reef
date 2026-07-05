//// On-disk package store: write extracted tarball entries under the cache dir
//// and build a canonical index for each installed package.

import gleam/bit_array
import gleam/dict
import gleam/dynamic/decode
import gleam/json
import gleam/list
import gleam/option.{type Option}
import gleam/result
import gleam/string
import reef_canonical/archive.{type ArchiveEntry}
import reef_canonical/config.{type Config}
import reef_canonical/index.{type IndexEntry, IndexEntry}
import simplifile

pub type StoreError {
  WriteError(path: String, reason: String)
}

/// Read an installed package's declared dependencies (name -> version) from its
/// `package/package.json`. Returns an empty list if there are none or the
/// manifest is unreadable.
pub fn dependencies(
  cfg: Config,
  name: String,
  version: String,
) -> List(#(String, String)) {
  let path = config.package_content_dir(cfg, name, version) <> "/package.json"
  case simplifile.read(path) {
    Ok(text) ->
      case json.parse(text, dependencies_decoder()) {
        Ok(deps) -> deps
        Error(_) -> []
      }
    Error(_) -> []
  }
}

fn dependencies_decoder() -> decode.Decoder(List(#(String, String))) {
  use deps <- decode.optional_field(
    "dependencies",
    [],
    decode.dict(decode.string, decode.string) |> decode.map(dict_to_list),
  )
  decode.success(deps)
}

fn dict_to_list(d: dict.Dict(String, String)) -> List(#(String, String)) {
  dict.to_list(d)
}

/// Write every extracted entry to disk under the package directory, then build
/// and persist the canonical index. Returns the index that was written.
pub fn install_entries(
  cfg: Config,
  name: String,
  version: String,
  entries: List(ArchiveEntry),
) -> Result(List(IndexEntry), StoreError) {
  let package_dir = config.package_dir(cfg, name, version)

  use _ <- result.try(write_all(package_dir, entries))

  let index_entries = build_index(entries)
  let index_path = package_dir <> "/" <> index.index_filename
  use _ <- result.try(
    simplifile.write(index_path, index.to_json(index_entries))
    |> map_err(index_path),
  )
  Ok(index_entries)
}

fn write_all(
  package_dir: String,
  entries: List(ArchiveEntry),
) -> Result(Nil, StoreError) {
  list.try_each(entries, fn(entry) {
    let path = package_dir <> "/" <> entry.name
    use _ <- result.try(
      simplifile.create_directory_all(dirname(path)) |> map_err(path),
    )
    simplifile.write_bits(path, entry.data) |> map_err(path)
  })
}

/// Build index entries from the extracted files: every `package/*.json`
/// resource that declares a canonical `url` (excluding manifest/index files).
fn build_index(entries: List(ArchiveEntry)) -> List(IndexEntry) {
  entries
  |> list.filter_map(fn(entry) {
    case is_indexable(entry.name) {
      False -> Error(Nil)
      True ->
        case bit_array.to_string(entry.data) {
          Error(_) -> Error(Nil)
          Ok(text) -> resource_to_index_entry(entry.name, text)
        }
    }
  })
}

fn is_indexable(name: String) -> Bool {
  string.starts_with(name, "package/")
  && string.ends_with(name, ".json")
  && !string.ends_with(name, "/package.json")
  && !string.ends_with(name, "/.index.json")
}

fn resource_to_index_entry(
  name: String,
  text: String,
) -> Result(IndexEntry, Nil) {
  case json.parse(text, resource_decoder()) {
    Ok(#(option.Some(url), resource_type, id, version)) ->
      Ok(IndexEntry(
        url: url,
        resource_type: option.unwrap(resource_type, "Resource"),
        id: id,
        version: version,
        file: strip_prefix(name, "package/"),
      ))
    // No canonical url — not resolvable, skip.
    _ -> Error(Nil)
  }
}

fn resource_decoder() -> decode.Decoder(
  #(Option(String), Option(String), Option(String), Option(String)),
) {
  use url <- decode.optional_field(
    "url",
    option.None,
    decode.optional(decode.string),
  )
  use resource_type <- decode.optional_field(
    "resourceType",
    option.None,
    decode.optional(decode.string),
  )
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
  decode.success(#(url, resource_type, id, version))
}

// --- small path/string helpers ---

fn dirname(path: String) -> String {
  case string.split(path, "/") {
    [] | [_] -> "."
    parts -> string.join(drop_last(parts), "/")
  }
}

fn drop_last(items: List(a)) -> List(a) {
  case list.reverse(items) {
    [] -> []
    [_, ..rest] -> list.reverse(rest)
  }
}

fn strip_prefix(s: String, prefix: String) -> String {
  case string.starts_with(s, prefix) {
    True -> string.drop_start(s, string.length(prefix))
    False -> s
  }
}

fn map_err(
  result: Result(a, simplifile.FileError),
  path: String,
) -> Result(a, StoreError) {
  result
  |> result.map_error(fn(e) { WriteError(path, string.inspect(e)) })
}
