/// Core types for the FHIR Canonical Manager
/// 
/// This module defines the fundamental data structures used throughout
/// the canonical manager for representing FHIR resources, packages, and
/// management operations.

import gleam/dict.{type Dict}
import gleam/option.{type Option}
import gleam/json.{type Json}
import gleam/string

/// Main canonical manager instance
pub type CanonicalManager {
  CanonicalManager(
    config: ManagerConfig,
    storage: StorageManager,
    registry_client: RegistryClient,
    resolver_cache: ResolverCache,
  )
}

/// Configuration for the canonical manager
pub type ManagerConfig {
  ManagerConfig(
    cache_dir: String,
    registry_url: String,
    auth_token: Option(String),
    max_cache_size: Int,
    cache_ttl_hours: Int,
    parallel_downloads: Int,
  )
}

/// Represents a FHIR resource with metadata
pub type FhirResource {
  FhirResource(
    id: String,
    resource_type: String,
    url: Option(String),
    version: Option(String),
    name: Option(String),
    package_id: String,
    content: Json,
  )
}

/// Information about a FHIR package
pub type PackageInfo {
  PackageInfo(
    id: String,
    version: String,
    name: String,
    description: Option(String),
    dependencies: List(PackageDependency),
    canonical_base: Option(String),
    fhir_versions: List(String),
  )
}

/// Dependency information for a package
pub type PackageDependency {
  PackageDependency(
    id: String,
    version: String,
  )
}

/// Storage manager for caching and persistence
pub type StorageManager {
  StorageManager(
    cache_dir: String,
    max_size: Int,
    compression_enabled: Bool,
    lru_cache: LruCache(String, FhirResource),
  )
}

/// Registry client for package operations
pub type RegistryClient {
  RegistryClient(
    base_url: String,
    auth_token: Option(String),
    user_agent: String,
    timeout_ms: Int,
    retry_attempts: Int,
  )
}

/// Cache for resolved canonical URLs
pub type ResolverCache {
  ResolverCache(
    url_cache: Dict(String, FhirResource),
    package_cache: Dict(String, PackageInfo),
    miss_cache: Dict(String, Int), // Track failed lookups
  )
}

/// LRU cache implementation placeholder (to be implemented in storage module)
pub type LruCache(k, v) {
  LruCache(
    capacity: Int,
    size: Int,
    items: Dict(k, CacheNode(k, v)),
    head: Option(CacheNode(k, v)),
    tail: Option(CacheNode(k, v)),
  )
}

/// Cache node for LRU implementation
pub type CacheNode(k, v) {
  CacheNode(
    key: k,
    value: v,
    prev: Option(CacheNode(k, v)),
    next: Option(CacheNode(k, v)),
  )
}

/// Search request parameters
pub type SearchRequest {
  SearchRequest(
    resource_type: Option(String),
    package_id: Option(String),
    canonical_base: Option(String),
    name_filter: Option(String),
    limit: Option(Int),
    offset: Option(Int),
  )
}

/// Search results
pub type SearchResult {
  SearchResult(
    resources: List(FhirResource),
    total_count: Int,
    has_more: Bool,
  )
}

/// Search parameter definition
pub type SearchParameter {
  SearchParameter(
    name: String,
    code: String,
    type_field: String,
    description: Option(String),
    expression: Option(String),
    target: List(String),
  )
}

/// Package installation options
pub type InstallOptions {
  InstallOptions(
    force_reinstall: Bool,
    include_dependencies: Bool,
    verify_integrity: Bool,
  )
}

/// Installation result
pub type InstallResult {
  InstallResult(
    package_info: PackageInfo,
    installed_dependencies: List(PackageInfo),
    resources_installed: Int,
  )
}

/// Helper functions for type creation

/// Create a default manager configuration
pub fn default_manager_config() -> ManagerConfig {
  ManagerConfig(
    cache_dir: get_default_cache_dir(),
    registry_url: "https://fs.get-ig.org/pkgs/",
    auth_token: option.None,
    max_cache_size: 1000,
    cache_ttl_hours: 24,
    parallel_downloads: 5,
  )
}

/// Create a default search request
pub fn default_search_request() -> SearchRequest {
  SearchRequest(
    resource_type: option.None,
    package_id: option.None,
    canonical_base: option.None,
    name_filter: option.None,
    limit: option.Some(50),
    offset: option.Some(0),
  )
}

/// Create default install options
pub fn default_install_options() -> InstallOptions {
  InstallOptions(
    force_reinstall: False,
    include_dependencies: True,
    verify_integrity: True,
  )
}

/// Get the default cache directory
fn get_default_cache_dir() -> String {
  // This would typically use environment variables or OS-specific defaults
  // For now, use a simple default
  "~/.fhir-canonical-cache"
}

/// Type checking helpers

/// Check if a resource matches search criteria
pub fn resource_matches_search(resource: FhirResource, request: SearchRequest) -> Bool {
  let type_match = case request.resource_type {
    option.Some(rt) -> resource.resource_type == rt
    option.None -> True
  }
  
  let package_match = case request.package_id {
    option.Some(pkg) -> resource.package_id == pkg
    option.None -> True
  }
  
  let name_match = case request.name_filter, resource.name {
    option.Some(filter), option.Some(name) -> string_contains_ignore_case(name, filter)
    option.Some(_), option.None -> False
    option.None, _ -> True
  }
  
  type_match && package_match && name_match
}

/// Check if a string contains another string (case insensitive)
fn string_contains_ignore_case(haystack: String, needle: String) -> Bool {
  let lower_haystack = string.lowercase(haystack)
  let lower_needle = string.lowercase(needle)
  string.contains(lower_haystack, lower_needle)
}