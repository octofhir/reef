/// Main canonical manager implementation
/// 
/// This module provides the primary interface for creating, configuring,
/// and operating the FHIR Canonical Manager.

import gleam/dict
import gleam/option.{type Option}
import gleam/result
import types.{
  type CanonicalManager, CanonicalManager,
  type ManagerConfig,
  type StorageManager, StorageManager,
  type RegistryClient, RegistryClient,
  type ResolverCache, ResolverCache,
  type LruCache, LruCache,
  type FhirResource,
  type PackageInfo,
  type SearchRequest,
  type SearchResult,
  type InstallOptions,
  type InstallResult,
}
import error.{
  type CanonicalManagerError,
  config_error,
  storage_error,
  registry_error,
  resolver_error,
}
import config

/// Create a new canonical manager with the given configuration
pub fn new(config: ManagerConfig) -> Result(CanonicalManager, CanonicalManagerError) {
  use _ <- result.try(config.validate_config(config))
  use storage_manager <- result.try(create_storage_manager(config))
  use registry_client <- result.try(create_registry_client(config))
  let resolver_cache = create_resolver_cache()
  
  Ok(CanonicalManager(
    config: config,
    storage: storage_manager,
    registry_client: registry_client,
    resolver_cache: resolver_cache,
  ))
}

/// Create a new canonical manager with default configuration
pub fn new_with_defaults() -> Result(CanonicalManager, CanonicalManagerError) {
  use config <- result.try(config.from_environment())
  new(config)
}

/// Create a new canonical manager for development
pub fn new_for_development() -> CanonicalManager {
  let dev_config = config.development_config()
  case new(dev_config) {
    Ok(manager) -> manager
    Error(_) -> panic as "Failed to create development canonical manager"
  }
}

/// Get the current configuration
pub fn get_config(manager: CanonicalManager) -> ManagerConfig {
  manager.config
}

/// Update the manager configuration
pub fn update_config(manager: CanonicalManager, new_config: ManagerConfig) -> Result(CanonicalManager, CanonicalManagerError) {
  use _ <- result.try(config.validate_config(new_config))
  use storage_manager <- result.try(create_storage_manager(new_config))
  use registry_client <- result.try(create_registry_client(new_config))
  
  Ok(CanonicalManager(
    ..manager,
    config: new_config,
    storage: storage_manager,
    registry_client: registry_client,
  ))
}

/// Clear all cached data
pub fn clear_cache(manager: CanonicalManager) -> CanonicalManager {
  let empty_cache = create_resolver_cache()
  let empty_storage = create_empty_storage_manager(manager.config)
  
  CanonicalManager(
    ..manager,
    storage: empty_storage,
    resolver_cache: empty_cache,
  )
}

/// Get cache statistics
pub type CacheStats {
  CacheStats(
    resource_cache_size: Int,
    package_cache_size: Int,
    miss_cache_size: Int,
    storage_cache_size: Int,
  )
}

pub fn get_cache_stats(manager: CanonicalManager) -> CacheStats {
  CacheStats(
    resource_cache_size: dict.size(manager.resolver_cache.url_cache),
    package_cache_size: dict.size(manager.resolver_cache.package_cache),
    miss_cache_size: dict.size(manager.resolver_cache.miss_cache),
    storage_cache_size: manager.storage.lru_cache.size,
  )
}

/// Resolve a canonical URL to a FHIR resource
pub fn resolve_canonical_url(manager: CanonicalManager, canonical_url: String) -> Result(Option(FhirResource), CanonicalManagerError) {
  // First check the URL cache
  case dict.get(manager.resolver_cache.url_cache, canonical_url) {
    Ok(resource) -> Ok(option.Some(resource))
    Error(_) -> {
      // Check miss cache to avoid repeated failures
      case dict.get(manager.resolver_cache.miss_cache, canonical_url) {
        Ok(_) -> Ok(option.None)
        Error(_) -> {
          // Attempt to resolve from storage and registry
          resolve_from_sources(manager, canonical_url)
        }
      }
    }
  }
}

/// Install a package by ID
pub fn install_package(manager: CanonicalManager, package_id: String, options: InstallOptions) -> Result(InstallResult, CanonicalManagerError) {
  // This is a placeholder implementation
  // Real implementation would download and install the package
  Error(registry_error("Package installation not yet implemented"))
}

/// Search for resources
pub fn search_resources(manager: CanonicalManager, request: SearchRequest) -> Result(SearchResult, CanonicalManagerError) {
  // This is a placeholder implementation
  // Real implementation would search through cached resources
  Ok(types.SearchResult(
    resources: [],
    total_count: 0,
    has_more: False,
  ))
}

/// Get all installed packages
pub fn get_installed_packages(manager: CanonicalManager) -> List(PackageInfo) {
  dict.values(manager.resolver_cache.package_cache)
}

/// Check if a package is installed
pub fn is_package_installed(manager: CanonicalManager, package_id: String) -> Bool {
  case dict.get(manager.resolver_cache.package_cache, package_id) {
    Ok(_) -> True
    Error(_) -> False
  }
}

/// Private helper functions

fn create_storage_manager(config: ManagerConfig) -> Result(StorageManager, CanonicalManagerError) {
  let lru_cache = LruCache(
    capacity: config.max_cache_size,
    size: 0,
    items: dict.new(),
    head: option.None,
    tail: option.None,
  )
  
  Ok(StorageManager(
    cache_dir: config.cache_dir,
    max_size: config.max_cache_size,
    compression_enabled: True,
    lru_cache: lru_cache,
  ))
}

fn create_empty_storage_manager(config: ManagerConfig) -> StorageManager {
  let lru_cache = LruCache(
    capacity: config.max_cache_size,
    size: 0,
    items: dict.new(),
    head: option.None,
    tail: option.None,
  )
  
  StorageManager(
    cache_dir: config.cache_dir,
    max_size: config.max_cache_size,
    compression_enabled: True,
    lru_cache: lru_cache,
  )
}

fn create_registry_client(config: ManagerConfig) -> Result(RegistryClient, CanonicalManagerError) {
  Ok(RegistryClient(
    base_url: config.registry_url,
    auth_token: config.auth_token,
    user_agent: "fhir-canonical-manager-gleam/0.1.0",
    timeout_ms: 30000,
    retry_attempts: 3,
  ))
}

fn create_resolver_cache() -> ResolverCache {
  ResolverCache(
    url_cache: dict.new(),
    package_cache: dict.new(),
    miss_cache: dict.new(),
  )
}

fn resolve_from_sources(manager: CanonicalManager, canonical_url: String) -> Result(Option(FhirResource), CanonicalManagerError) {
  // This is a placeholder implementation
  // Real implementation would:
  // 1. Check local storage
  // 2. Search through installed packages
  // 3. Query remote registry if needed
  // 4. Cache the result (success or failure)
  
  Error(resolver_error("Resource resolution not yet implemented"))
}

/// Health check for the canonical manager
pub type HealthStatus {
  Healthy
  Degraded(issues: List(String))
  Unhealthy(errors: List(String))
}

pub fn health_check(manager: CanonicalManager) -> HealthStatus {
  let mut issues = []
  let mut errors = []
  
  // Check cache directory accessibility
  // In real implementation, this would check file system access
  
  // Check registry connectivity
  // In real implementation, this would ping the registry
  
  // Check cache size limits
  let cache_stats = get_cache_stats(manager)
  case cache_stats.storage_cache_size > manager.config.max_cache_size {
    True -> issues = ["Cache size exceeds limit", ..issues]
    False -> Nil
  }
  
  case errors, issues {
    [], [] -> Healthy
    [], _ -> Degraded(issues)
    _, _ -> Unhealthy(errors)
  }
}

/// Manager lifecycle management

pub fn start(manager: CanonicalManager) -> Result(CanonicalManager, CanonicalManagerError) {
  // Initialize storage directories, warm up caches, etc.
  // For now, just return the manager as-is
  Ok(manager)
}

pub fn stop(manager: CanonicalManager) -> Result(Nil, CanonicalManagerError) {
  // Flush caches, close connections, cleanup resources
  // For now, this is a no-op
  Ok(Nil)
}

pub fn restart(manager: CanonicalManager) -> Result(CanonicalManager, CanonicalManagerError) {
  use _ <- result.try(stop(manager))
  let fresh_manager = clear_cache(manager)
  start(fresh_manager)
}