//// Fetch package tarballs from a FHIR registry over HTTP.
////
//// MVP uses the tarball-direct protocol: `GET <registry>/<name>/<version>`
//// returns the `.tgz` bytes (often via a redirect, which we follow).

import gleam/bit_array
import gleam/dynamic/decode
import gleam/http/request
import gleam/httpc
import gleam/int
import gleam/json
import gleam/result
import reef_canonical/config.{type Config}

pub type RegistryError {
  BadUrl(String)
  HttpError(String)
  NotFound(name: String, version: String)
  UnexpectedStatus(Int)
  MetadataError(name: String, reason: String)
}

/// Resolve a version spec to a concrete version. `"latest"` or `""` queries the
/// registry's npm metadata for the `dist-tags.latest`; any other value is taken
/// as an explicit version (a wrong one surfaces as a 404 at download time).
///
/// MVP: only `latest` and exact versions — semver ranges are not resolved yet.
pub fn resolve_version(
  cfg: Config,
  name: String,
  spec: String,
) -> Result(String, RegistryError) {
  case spec {
    "latest" | "" -> fetch_latest_version(cfg, name)
    explicit -> Ok(explicit)
  }
}

fn fetch_latest_version(
  cfg: Config,
  name: String,
) -> Result(String, RegistryError) {
  let url = config.metadata_url(cfg, name)
  use base <- result.try(request.to(url) |> result.replace_error(BadUrl(url)))
  let req = request.set_body(base, <<>>)

  use resp <- result.try(
    httpc.configure()
    |> httpc.follow_redirects(True)
    |> httpc.dispatch_bits(req)
    |> result.map_error(fn(e) { HttpError(describe_http_error(e)) }),
  )

  case resp.status {
    200 -> {
      use text <- result.try(
        bit_array.to_string(resp.body)
        |> result.replace_error(MetadataError(name, "response not UTF-8")),
      )
      json.parse(text, latest_decoder())
      |> result.map_error(fn(_) {
        MetadataError(name, "no dist-tags.latest in metadata")
      })
    }
    404 -> Error(NotFound(name, "latest"))
    other -> Error(UnexpectedStatus(other))
  }
}

fn latest_decoder() -> decode.Decoder(String) {
  decode.at(["dist-tags", "latest"], decode.string)
}

/// Download the raw `.tgz` bytes for a package version.
pub fn download_tarball(
  cfg: Config,
  name: String,
  version: String,
) -> Result(BitArray, RegistryError) {
  let url = config.tarball_url(cfg, name, version)
  use base <- result.try(request.to(url) |> result.replace_error(BadUrl(url)))
  let req = request.set_body(base, <<>>)

  use resp <- result.try(
    httpc.configure()
    |> httpc.follow_redirects(True)
    |> httpc.dispatch_bits(req)
    |> result.map_error(fn(e) { HttpError(describe_http_error(e)) }),
  )

  case resp.status {
    200 -> Ok(resp.body)
    404 -> Error(NotFound(name, version))
    other -> Error(UnexpectedStatus(other))
  }
}

fn describe_http_error(_e: httpc.HttpError) -> String {
  "request failed"
}

/// Human-readable rendering of a registry error.
pub fn error_to_string(err: RegistryError) -> String {
  case err {
    BadUrl(u) -> "invalid registry URL: " <> u
    HttpError(m) -> "network error: " <> m
    NotFound(n, v) -> "package not found: " <> n <> "@" <> v
    UnexpectedStatus(s) ->
      "registry returned unexpected status " <> int.to_string(s)
    MetadataError(n, r) -> "cannot resolve version for " <> n <> ": " <> r
  }
}
