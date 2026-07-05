//// reef_canonical — FHIR package manager.
////
//// Public API for installing FHIR packages from a registry and resolving
//// canonical URLs against what is installed. Ideas from
//// octofhir/canonical-manager. Covers download → extract → index → resolve,
//// semver-range version resolution, and transitive dependency install.
//// SQLite indexing, content-addressable storage and lockfiles are future work.

import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import reef_canonical/archive
import reef_canonical/config.{type Config}
import reef_canonical/index.{type IndexEntry}
import reef_canonical/lockfile.{type LockEntry, LockEntry}
import reef_canonical/registry
import reef_canonical/resolver.{type Resolved}
import reef_canonical/store
import simplifile

pub type InstallError {
  DownloadFailed(registry.RegistryError)
  ExtractFailed(archive.ArchiveError)
  StoreFailed(store.StoreError)
}

pub type InstallReport {
  InstallReport(name: String, version: String, resource_count: Int)
}

/// Default configuration (official registry, `~/.fhir/packages` cache).
pub fn default_config() -> Config {
  config.default()
}

/// Install a package, resolving a version spec first. `"latest"` (or `""`)
/// resolves to the registry's newest release; any other value is an explicit
/// version. Use this when the caller may not know the exact version.
pub fn install_spec(
  cfg: Config,
  name: String,
  version_spec: String,
) -> Result(InstallReport, InstallError) {
  use version <- result.try(
    registry.resolve_version(cfg, name, version_spec)
    |> result.map_error(DownloadFailed),
  )
  install(cfg, name, version)
}

/// Install a package version: download its tarball, extract it into the cache
/// and build the canonical index.
pub fn install(
  cfg: Config,
  name: String,
  version: String,
) -> Result(InstallReport, InstallError) {
  use tgz <- result.try(
    registry.download_tarball(cfg, name, version)
    |> result.map_error(DownloadFailed),
  )
  use entries <- result.try(
    archive.extract_tgz(tgz) |> result.map_error(ExtractFailed),
  )
  use indexed <- result.try(
    store.install_entries(cfg, name, version, entries)
    |> result.map_error(StoreFailed),
  )
  Ok(InstallReport(name, version, list.length(indexed)))
}

/// One installed package in a dependency-tree install.
pub type Installed {
  Installed(name: String, version: String, resource_count: Int)
}

pub type TreeReport {
  TreeReport(installed: List(Installed), failed: List(String))
}

/// Install a package and, transitively, all its declared dependencies. Packages
/// already visited (by name) are installed once. Best-effort: a dependency that
/// fails to install is recorded in `failed` and does not abort the rest.
pub fn install_tree(
  cfg: Config,
  name: String,
  version_spec: String,
) -> TreeReport {
  install_worklist(cfg, [#(name, version_spec)], set.new(), TreeReport([], []))
}

fn install_worklist(
  cfg: Config,
  worklist: List(#(String, String)),
  visited: Set(String),
  acc: TreeReport,
) -> TreeReport {
  case worklist {
    [] -> TreeReport(list.reverse(acc.installed), list.reverse(acc.failed))
    [#(name, spec), ..rest] ->
      case set.contains(visited, name) {
        True -> install_worklist(cfg, rest, visited, acc)
        False -> {
          let visited = set.insert(visited, name)
          case install_spec(cfg, name, spec) {
            Ok(report) -> {
              let deps = store.dependencies(cfg, name, report.version)
              install_worklist(
                cfg,
                list.append(rest, deps),
                visited,
                TreeReport(
                  [
                    Installed(
                      report.name,
                      report.version,
                      report.resource_count,
                    ),
                    ..acc.installed
                  ],
                  acc.failed,
                ),
              )
            }
            Error(e) ->
              install_worklist(
                cfg,
                rest,
                visited,
                TreeReport(acc.installed, [
                  name <> "@" <> spec <> ": " <> install_error_to_string(e),
                  ..acc.failed
                ]),
              )
          }
        }
      }
  }
}

/// Write a lockfile capturing the exact versions a tree install resolved.
pub fn write_lock(path: String, report: TreeReport) -> Result(Nil, String) {
  let entries =
    list.map(report.installed, fn(i) { LockEntry(i.name, i.version) })
  simplifile.write(path, lockfile.to_json(entries))
  |> result.map_error(fn(e) { "cannot write lockfile: " <> string.inspect(e) })
}

/// Reinstall the exact versions recorded in a lockfile.
pub fn restore(cfg: Config, path: String) -> Result(TreeReport, String) {
  use text <- result.try(
    simplifile.read(path)
    |> result.map_error(fn(e) { "cannot read lockfile: " <> string.inspect(e) }),
  )
  use entries <- result.try(
    lockfile.from_json(text)
    |> result.map_error(fn(_) { "invalid lockfile: " <> path }),
  )
  // A lockfile already lists the full tree at exact versions — install each
  // directly, without re-expanding dependencies.
  let report =
    list.fold(entries, TreeReport([], []), fn(acc, e) {
      case install(cfg, e.name, e.version) {
        Ok(r) ->
          TreeReport(
            [Installed(r.name, r.version, r.resource_count), ..acc.installed],
            acc.failed,
          )
        Error(err) ->
          TreeReport(acc.installed, [
            e.name <> "@" <> e.version <> ": " <> install_error_to_string(err),
            ..acc.failed
          ])
      }
    })
  Ok(TreeReport(list.reverse(report.installed), list.reverse(report.failed)))
}

/// Remove an installed package version from the cache.
pub fn remove(
  cfg: Config,
  name: String,
  version: String,
) -> Result(Nil, String) {
  let dir = config.package_dir(cfg, name, version)
  case simplifile.is_directory(dir) {
    Ok(True) ->
      simplifile.delete(dir)
      |> result.map_error(fn(e) { "cannot remove: " <> string.inspect(e) })
    _ -> Error("not installed: " <> name <> "-" <> version)
  }
}

/// Resolve a canonical URL against installed packages.
pub fn resolve(
  cfg: Config,
  canonical_url: String,
) -> Result(Resolved, resolver.ResolveError) {
  resolver.resolve(cfg, canonical_url)
}

/// List installed package directory names.
pub fn list_installed(
  cfg: Config,
) -> Result(List(String), resolver.ResolveError) {
  resolver.list_installed(cfg)
}

/// Human-readable rendering of an install error.
pub fn install_error_to_string(err: InstallError) -> String {
  case err {
    DownloadFailed(e) -> registry.error_to_string(e)
    ExtractFailed(e) -> "extract failed: " <> archive_error_to_string(e)
    StoreFailed(store.WriteError(path, reason)) ->
      "write failed at " <> path <> ": " <> reason
  }
}

fn archive_error_to_string(err: archive.ArchiveError) -> String {
  case err {
    archive.GunzipError(m) -> m
    archive.UntarError(m) -> m
  }
}

/// Convenience: describe an install report on one line.
pub fn report_to_string(report: InstallReport) -> String {
  report.name
  <> "@"
  <> report.version
  <> " — "
  <> int.to_string(report.resource_count)
  <> " canonical resources indexed"
}

/// Re-export for callers that want to inspect index entries.
pub type Entry =
  IndexEntry
