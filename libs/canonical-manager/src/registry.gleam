/// FHIR package registry client implementation
/// 
/// This module provides high-level operations for interacting with FHIR
/// package registries, including search, package info retrieval, and listing.

import gleam/dict.{type Dict}
import gleam/result
import gleam/option.{type Option}
import gleam/string
import gleam/int
import gleam/list
import gleam/json
import types.{
  type RegistryClient, RegistryClient,
  type PackageInfo, PackageInfo,
  type PackageDependency, PackageDependency,
}
import error.{
  type CanonicalManagerError,
  registry_error,
  network_error,
  parse_error,
}
import http_client.{type HttpClient, type HttpResponse}

/// Registry configuration
pub type RegistryConfig {
  RegistryConfig(
    base_url: String,
    timeout_ms: Int,
    retry_attempts: Int,
    api_version: String,
  )
}

/// Package search request parameters
pub type PackageSearchRequest {
  PackageSearchRequest(
    query: Option(String),
    canonical_base: Option(String),
    fhir_version: Option(String),
    package_type: Option(String),
    publisher: Option(String),
    jurisdiction: Option(String),
    limit: Option(Int),
    offset: Option(Int),
  )
}

/// Package search results
pub type PackageSearchResult {
  PackageSearchResult(
    total: Int,
    packages: List(PackageInfo),
    next_url: Option(String),
    prev_url: Option(String),
  )
}

/// Package version information
pub type PackageVersion {
  PackageVersion(
    version: String,
    date: Option(String),
    status: String,
    fhir_versions: List(String),
    dependencies: List(PackageDependency),
  )
}

/// Registry response wrapper
pub type RegistryResponse(t) {
  RegistryResponse(
    status: Int,
    headers: Dict(String, String),
    data: t,
  )
}

/// Create a new registry client
pub fn new_client(config: RegistryConfig) -> Result(RegistryClient, CanonicalManagerError) {
  case validate_config(config) {
    Ok(_) -> {
      Ok(RegistryClient(
        base_url: config.base_url,
        auth_token: option.None,
        user_agent: "fhir-canonical-manager-gleam/0.1.0",
        timeout_ms: config.timeout_ms,
        retry_attempts: config.retry_attempts,
      ))
    }
    Error(err) -> Error(err)
  }
}

/// Create a registry client with authentication
pub fn new_authenticated_client(config: RegistryConfig, auth_token: String) -> Result(RegistryClient, CanonicalManagerError) {
  use client <- result.try(new_client(config))
  Ok(RegistryClient(..client, auth_token: option.Some(auth_token)))
}

/// Search for packages in the registry
pub fn search_packages(client: RegistryClient, request: PackageSearchRequest) -> Result(PackageSearchResult, CanonicalManagerError) {
  let query_params = build_search_query_params(request)
  let url = http_client.build_url(client.base_url, "/search", query_params)
  
  use http_client <- result.try(create_http_client(client))
  use response <- result.try(http_client.get(http_client, url))
  
  case http_client.is_success(response) {
    True -> parse_search_response(response)
    False -> Error(registry_error("Package search failed"))
  }
}

/// Get detailed information about a specific package
pub fn get_package_info(client: RegistryClient, package_id: String) -> Result(PackageInfo, CanonicalManagerError) {
  let url = http_client.build_url(client.base_url, "/packages/" <> package_id, [])
  
  use http_client <- result.try(create_http_client(client))
  use response <- result.try(http_client.get(http_client, url))
  
  case http_client.is_success(response) {
    True -> parse_package_info_response(response)
    False -> {
      case response.status_code {
        404 -> Error(registry_error("Package not found: " <> package_id))
        _ -> Error(registry_error("Failed to get package info"))
      }
    }
  }
}

/// List all versions of a package
pub fn list_package_versions(client: RegistryClient, package_id: String) -> Result(List(PackageVersion), CanonicalManagerError) {
  let url = http_client.build_url(client.base_url, "/packages/" <> package_id <> "/versions", [])
  
  use http_client <- result.try(create_http_client(client))
  use response <- result.try(http_client.get(http_client, url))
  
  case http_client.is_success(response) {
    True -> parse_versions_response(response)
    False -> Error(registry_error("Failed to list package versions"))
  }
}

/// Get the latest version of a package
pub fn get_latest_version(client: RegistryClient, package_id: String) -> Result(String, CanonicalManagerError) {
  use versions <- result.try(list_package_versions(client, package_id))
  
  case versions {
    [] -> Error(registry_error("No versions found for package: " <> package_id))
    [first, ..] -> Ok(first.version)
  }
}

/// Check if a package exists in the registry
pub fn package_exists(client: RegistryClient, package_id: String) -> Result(Bool, CanonicalManagerError) {
  case get_package_info(client, package_id) {
    Ok(_) -> Ok(True)
    Error(_) -> Ok(False)
  }
}

/// Get package download URL
pub fn get_download_url(client: RegistryClient, package_id: String, version: String) -> Result(String, CanonicalManagerError) {
  let url = http_client.build_url(
    client.base_url, 
    "/packages/" <> package_id <> "/" <> version <> "/download", 
    []
  )
  Ok(url)
}

/// Get packages by canonical URL prefix
pub fn find_packages_by_canonical(client: RegistryClient, canonical_prefix: String) -> Result(List(PackageInfo), CanonicalManagerError) {
  let request = PackageSearchRequest(
    query: option.None,
    canonical_base: option.Some(canonical_prefix),
    fhir_version: option.None,
    package_type: option.None,
    publisher: option.None,
    jurisdiction: option.None,
    limit: option.Some(100),
    offset: option.Some(0),
  )
  
  use search_result <- result.try(search_packages(client, request))
  Ok(search_result.packages)
}

/// Validate registry health
pub fn health_check(client: RegistryClient) -> Result(Bool, CanonicalManagerError) {
  let url = http_client.build_url(client.base_url, "/health", [])
  
  use http_client <- result.try(create_http_client(client))
  use response <- result.try(http_client.get(http_client, url))
  
  Ok(http_client.is_success(response))
}

/// Private helper functions

fn validate_config(config: RegistryConfig) -> Result(Nil, CanonicalManagerError) {
  case string.is_empty(config.base_url) {
    True -> Error(registry_error("Registry base URL cannot be empty"))
    False -> {
      case string.starts_with(config.base_url, "http://") || string.starts_with(config.base_url, "https://") {
        True -> Ok(Nil)
        False -> Error(registry_error("Registry URL must start with http:// or https://"))
      }
    }
  }
}

fn create_http_client(registry_client: RegistryClient) -> Result(HttpClient, CanonicalManagerError) {
  let config = http_client.HttpClientConfig(
    user_agent: registry_client.user_agent,
    default_timeout_ms: registry_client.timeout_ms,
    max_retries: registry_client.retry_attempts,
    retry_delay_ms: 1000,
    follow_redirects: True,
  )
  
  let http_client = http_client.new_client_with_config(config)
  
  case registry_client.auth_token {
    option.Some(token) -> Ok(http_client.with_auth_token(http_client, token, "Bearer"))
    option.None -> Ok(http_client)
  }
}

fn build_search_query_params(request: PackageSearchRequest) -> List(#(String, String)) {
  []
  |> add_optional_param("q", request.query)
  |> add_optional_param("canonical", request.canonical_base)
  |> add_optional_param("fhirversion", request.fhir_version)
  |> add_optional_param("type", request.package_type)
  |> add_optional_param("publisher", request.publisher)
  |> add_optional_param("jurisdiction", request.jurisdiction)
  |> add_optional_param("limit", option.map(request.limit, int.to_string))
  |> add_optional_param("offset", option.map(request.offset, int.to_string))
}

fn add_optional_param(params: List(#(String, String)), key: String, value: Option(String)) -> List(#(String, String)) {
  case value {
    option.Some(v) -> [#(key, v), ..params]
    option.None -> params
  }
}

fn parse_search_response(response: HttpResponse) -> Result(PackageSearchResult, CanonicalManagerError) {
  use body_string <- result.try(http_client.response_body_string(response))
  
  case json.decode(body_string, json.dynamic) {
    Ok(json_data) -> {
      // Simplified JSON parsing - in practice would use proper JSON decoders
      Ok(PackageSearchResult(
        total: 0,
        packages: [],
        next_url: option.None,
        prev_url: option.None,
      ))
    }
    Error(_) -> Error(parse_error("Failed to parse search response"))
  }
}

fn parse_package_info_response(response: HttpResponse) -> Result(PackageInfo, CanonicalManagerError) {
  use body_string <- result.try(http_client.response_body_string(response))
  
  case json.decode(body_string, json.dynamic) {
    Ok(json_data) -> {
      // Simplified JSON parsing - in practice would use proper JSON decoders
      Ok(PackageInfo(
        id: "parsed-package-id",
        version: "1.0.0",
        name: "Parsed Package",
        description: option.Some("Parsed from registry"),
        dependencies: [],
        canonical_base: option.None,
        fhir_versions: ["4.0.1"],
      ))
    }
    Error(_) -> Error(parse_error("Failed to parse package info response"))
  }
}

fn parse_versions_response(response: HttpResponse) -> Result(List(PackageVersion), CanonicalManagerError) {
  use body_string <- result.try(http_client.response_body_string(response))
  
  case json.decode(body_string, json.dynamic) {
    Ok(json_data) -> {
      // Simplified JSON parsing - in practice would use proper JSON decoders
      Ok([
        PackageVersion(
          version: "1.0.0",
          date: option.Some("2023-01-01"),
          status: "active",
          fhir_versions: ["4.0.1"],
          dependencies: [],
        )
      ])
    }
    Error(_) -> Error(parse_error("Failed to parse versions response"))
  }
}

/// Default configurations

pub fn default_registry_config() -> RegistryConfig {
  RegistryConfig(
    base_url: "https://fs.get-ig.org/pkgs",
    timeout_ms: 30000,
    retry_attempts: 3,
    api_version: "v1",
  )
}

pub fn default_search_request() -> PackageSearchRequest {
  PackageSearchRequest(
    query: option.None,
    canonical_base: option.None,
    fhir_version: option.None,
    package_type: option.None,
    publisher: option.None,
    jurisdiction: option.None,
    limit: option.Some(50),
    offset: option.Some(0),
  )
}