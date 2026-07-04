//// Configuration for the FHIR package manager: which registry to fetch from
//// and where to cache installed packages on disk.
////
//// MVP: sensible defaults, no config file yet. The store layout mirrors the
//// FHIR community convention (`~/.fhir/packages/<name>-<version>/package/`) so
//// packages installed by reef are visible to SUSHI / IG Publisher and vice
//// versa.

import gleam/string

pub type Config {
  Config(registry: String, cache_dir: String)
}

@external(erlang, "archive_ffi", "home_dir")
fn home_dir() -> String

/// The default FHIR package registry (tarball-direct protocol).
pub const default_registry = "https://packages.fhir.org"

/// Default configuration: official registry, `~/.fhir/packages` cache.
pub fn default() -> Config {
  Config(registry: default_registry, cache_dir: default_cache_dir())
}

/// `~/.fhir/packages`, the community-standard package cache location.
pub fn default_cache_dir() -> String {
  home_dir() <> "/.fhir/packages"
}

/// Directory a specific package version is installed into:
/// `<cache_dir>/<name>-<version>`.
pub fn package_dir(config: Config, name: String, version: String) -> String {
  config.cache_dir <> "/" <> name <> "-" <> version
}

/// The `package/` subdirectory holding the actual FHIR resource files, per the
/// npm package layout FHIR tarballs use.
pub fn package_content_dir(
  config: Config,
  name: String,
  version: String,
) -> String {
  package_dir(config, name, version) <> "/package"
}

/// URL of a package tarball on the registry (tarball-direct protocol):
/// `<registry>/<name>/<version>`.
pub fn tarball_url(config: Config, name: String, version: String) -> String {
  join_url(config.registry, name) <> "/" <> version
}

/// URL of a package's npm-style metadata document: `<registry>/<name>`.
/// Returns `{ "dist-tags": { "latest": … }, "versions": { … } }`.
pub fn metadata_url(config: Config, name: String) -> String {
  join_url(config.registry, name)
}

fn join_url(base: String, path: String) -> String {
  case string.ends_with(base, "/") {
    True -> base <> path
    False -> base <> "/" <> path
  }
}
