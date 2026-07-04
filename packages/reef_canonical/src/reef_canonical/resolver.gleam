//// Resolve a canonical URL to the resource that defines it, by scanning the
//// per-package indexes written at install time.

import gleam/list
import gleam/option
import gleam/result
import gleam/string
import reef_canonical/config.{type Config}
import reef_canonical/index.{type IndexEntry}
import simplifile

pub type ResolveError {
  NotInstalled
  Unresolved(url: String)
  ReadError(path: String)
}

pub type Resolved {
  Resolved(entry: IndexEntry, package_dir: String, content: String)
}

/// Resolve a canonical URL (optionally `url|version`) to its resource.
pub fn resolve(
  cfg: Config,
  canonical_url: String,
) -> Result(Resolved, ResolveError) {
  use dirs <- result.try(
    simplifile.read_directory(cfg.cache_dir)
    |> result.replace_error(NotInstalled),
  )

  let found =
    list.fold(dirs, option.None, fn(acc, dir) {
      case acc {
        option.Some(_) -> acc
        option.None ->
          lookup_in_package(cfg.cache_dir <> "/" <> dir, canonical_url)
      }
    })

  case found {
    option.Some(#(package_dir, entry)) -> read_resource(package_dir, entry)
    option.None -> Error(Unresolved(canonical_url))
  }
}

fn lookup_in_package(
  package_dir: String,
  canonical_url: String,
) -> option.Option(#(String, IndexEntry)) {
  let index_path = package_dir <> "/" <> index.index_filename
  case simplifile.read(index_path) {
    Error(_) -> option.None
    Ok(text) ->
      case index.from_json(text) {
        Error(_) -> option.None
        Ok(entries) ->
          index.find(entries, canonical_url)
          |> option.map(fn(e) { #(package_dir, e) })
      }
  }
}

fn read_resource(
  package_dir: String,
  entry: IndexEntry,
) -> Result(Resolved, ResolveError) {
  let path = package_dir <> "/package/" <> entry.file
  case simplifile.read(path) {
    Ok(content) -> Ok(Resolved(entry, package_dir, content))
    Error(_) -> Error(ReadError(path))
  }
}

/// Human-readable rendering of a resolve error.
pub fn error_to_string(err: ResolveError) -> String {
  case err {
    NotInstalled -> "no packages installed"
    Unresolved(u) -> "could not resolve canonical URL: " <> u
    ReadError(p) -> "failed to read resource file: " <> p
  }
}

/// List installed package directory names — those that actually contain a
/// `package/package.json`, ignoring lock files and stray cache artifacts.
pub fn list_installed(cfg: Config) -> Result(List(String), ResolveError) {
  use entries <- result.try(
    simplifile.read_directory(cfg.cache_dir)
    |> result.replace_error(NotInstalled),
  )
  entries
  |> list.filter(fn(name) {
    let manifest = cfg.cache_dir <> "/" <> name <> "/package/package.json"
    case simplifile.is_file(manifest) {
      Ok(True) -> True
      _ -> False
    }
  })
  |> list.sort(string.compare)
  |> Ok
}
