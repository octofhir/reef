//// Fetch package tarballs from a FHIR registry over HTTP.
////
//// MVP uses the tarball-direct protocol: `GET <registry>/<name>/<version>`
//// returns the `.tgz` bytes (often via a redirect, which we follow).

import gleam/http/request
import gleam/httpc
import gleam/int
import gleam/result
import reef_canonical/config.{type Config}

pub type RegistryError {
  BadUrl(String)
  HttpError(String)
  NotFound(name: String, version: String)
  UnexpectedStatus(Int)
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
  }
}
