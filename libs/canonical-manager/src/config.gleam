/// Configuration management for the FHIR Canonical Manager
/// 
/// This module provides utilities for loading, validating, and managing
/// canonical manager configuration from various sources.

import gleam/option.{type Option}
import gleam/result
import gleam/string
import gleam/int
import types.{type ManagerConfig, ManagerConfig}
import error.{
  type CanonicalManagerError, 
  config_error, 
  ConfigError,
  InvalidCacheDir,
  InvalidRegistryUrl,
  InvalidAuthToken,
  InvalidCacheSize,
  MissingRequiredConfig,
  ConfigFileNotFound,
  ConfigParseError
}

/// Configuration builder for easy config construction
pub type ConfigBuilder {
  ConfigBuilder(
    cache_dir: Option(String),
    registry_url: Option(String),
    auth_token: Option(String),
    max_cache_size: Option(Int),
    cache_ttl_hours: Option(Int),
    parallel_downloads: Option(Int),
  )
}

/// Create a new config builder with default values
pub fn new_builder() -> ConfigBuilder {
  ConfigBuilder(
    cache_dir: option.None,
    registry_url: option.Some("https://fs.get-ig.org/pkgs/"),
    auth_token: option.None,
    max_cache_size: option.Some(1000),
    cache_ttl_hours: option.Some(24),
    parallel_downloads: option.Some(5),
  )
}

/// Set cache directory in builder
pub fn with_cache_dir(builder: ConfigBuilder, cache_dir: String) -> ConfigBuilder {
  ConfigBuilder(..builder, cache_dir: option.Some(cache_dir))
}

/// Set registry URL in builder
pub fn with_registry_url(builder: ConfigBuilder, registry_url: String) -> ConfigBuilder {
  ConfigBuilder(..builder, registry_url: option.Some(registry_url))
}

/// Set auth token in builder
pub fn with_auth_token(builder: ConfigBuilder, auth_token: String) -> ConfigBuilder {
  ConfigBuilder(..builder, auth_token: option.Some(auth_token))
}

/// Set max cache size in builder
pub fn with_max_cache_size(builder: ConfigBuilder, max_cache_size: Int) -> ConfigBuilder {
  ConfigBuilder(..builder, max_cache_size: option.Some(max_cache_size))
}

/// Set cache TTL in builder
pub fn with_cache_ttl_hours(builder: ConfigBuilder, cache_ttl_hours: Int) -> ConfigBuilder {
  ConfigBuilder(..builder, cache_ttl_hours: option.Some(cache_ttl_hours))
}

/// Set parallel downloads in builder
pub fn with_parallel_downloads(builder: ConfigBuilder, parallel_downloads: Int) -> ConfigBuilder {
  ConfigBuilder(..builder, parallel_downloads: option.Some(parallel_downloads))
}

/// Build the final configuration
pub fn build(builder: ConfigBuilder) -> Result(ManagerConfig, CanonicalManagerError) {
  case builder.cache_dir {
    option.None -> Error(config_error("Cache directory is required"))
    option.Some(cache_dir) -> {
      let registry_url = option.unwrap(builder.registry_url, "https://fs.get-ig.org/pkgs/")
      let max_cache_size = option.unwrap(builder.max_cache_size, 1000)
      let cache_ttl_hours = option.unwrap(builder.cache_ttl_hours, 24)
      let parallel_downloads = option.unwrap(builder.parallel_downloads, 5)
      
      // Validate configuration values
      use _ <- result.try(validate_cache_dir(cache_dir))
      use _ <- result.try(validate_registry_url(registry_url))
      use _ <- result.try(validate_cache_size(max_cache_size))
      use _ <- result.try(validate_cache_ttl(cache_ttl_hours))
      use _ <- result.try(validate_parallel_downloads(parallel_downloads))
      
      // Validate auth token if provided
      case builder.auth_token {
        option.Some(token) -> {
          use _ <- result.try(validate_auth_token(token))
          Ok(ManagerConfig(
            cache_dir: cache_dir,
            registry_url: registry_url,
            auth_token: option.Some(token),
            max_cache_size: max_cache_size,
            cache_ttl_hours: cache_ttl_hours,
            parallel_downloads: parallel_downloads,
          ))
        }
        option.None -> Ok(ManagerConfig(
          cache_dir: cache_dir,
          registry_url: registry_url,
          auth_token: option.None,
          max_cache_size: max_cache_size,
          cache_ttl_hours: cache_ttl_hours,
          parallel_downloads: parallel_downloads,
        ))
      }
    }
  }
}

/// Load configuration from environment variables
pub fn from_environment() -> Result(ManagerConfig, CanonicalManagerError) {
  let builder = new_builder()
    |> with_cache_dir_from_env()
    |> with_registry_url_from_env()
    |> with_auth_token_from_env()
    |> with_max_cache_size_from_env()
    |> with_cache_ttl_from_env()
    |> with_parallel_downloads_from_env()
  
  build(builder)
}

/// Configuration validation functions

fn validate_cache_dir(cache_dir: String) -> Result(Nil, CanonicalManagerError) {
  case string.is_empty(cache_dir) {
    True -> Error(config_error("Cache directory cannot be empty"))
    False -> Ok(Nil)
  }
}

fn validate_registry_url(registry_url: String) -> Result(Nil, CanonicalManagerError) {
  case string.starts_with(registry_url, "http://") || string.starts_with(registry_url, "https://") {
    True -> Ok(Nil)
    False -> Error(config_error("Registry URL must start with http:// or https://"))
  }
}

fn validate_auth_token(auth_token: String) -> Result(Nil, CanonicalManagerError) {
  case string.is_empty(auth_token) {
    True -> Error(config_error("Auth token cannot be empty"))
    False -> Ok(Nil)
  }
}

fn validate_cache_size(cache_size: Int) -> Result(Nil, CanonicalManagerError) {
  case cache_size > 0 {
    True -> Ok(Nil)
    False -> Error(config_error("Cache size must be greater than 0"))
  }
}

fn validate_cache_ttl(cache_ttl: Int) -> Result(Nil, CanonicalManagerError) {
  case cache_ttl > 0 {
    True -> Ok(Nil)
    False -> Error(config_error("Cache TTL must be greater than 0 hours"))
  }
}

fn validate_parallel_downloads(parallel_downloads: Int) -> Result(Nil, CanonicalManagerError) {
  case parallel_downloads > 0 && parallel_downloads <= 20 {
    True -> Ok(Nil)
    False -> Error(config_error("Parallel downloads must be between 1 and 20"))
  }
}

/// Environment variable helpers (placeholder implementations)

fn with_cache_dir_from_env(builder: ConfigBuilder) -> ConfigBuilder {
  // In a real implementation, this would read from environment variables
  // For now, use a default path
  with_cache_dir(builder, get_default_cache_dir())
}

fn with_registry_url_from_env(builder: ConfigBuilder) -> ConfigBuilder {
  // In a real implementation, this would read FHIR_REGISTRY_URL env var
  builder
}

fn with_auth_token_from_env(builder: ConfigBuilder) -> ConfigBuilder {
  // In a real implementation, this would read FHIR_AUTH_TOKEN env var
  builder
}

fn with_max_cache_size_from_env(builder: ConfigBuilder) -> ConfigBuilder {
  // In a real implementation, this would read FHIR_CACHE_SIZE env var
  builder
}

fn with_cache_ttl_from_env(builder: ConfigBuilder) -> ConfigBuilder {
  // In a real implementation, this would read FHIR_CACHE_TTL env var
  builder
}

fn with_parallel_downloads_from_env(builder: ConfigBuilder) -> ConfigBuilder {
  // In a real implementation, this would read FHIR_PARALLEL_DOWNLOADS env var
  builder
}

/// Get the default cache directory
fn get_default_cache_dir() -> String {
  // This would typically use environment variables or OS-specific defaults
  // For now, use a simple default
  "~/.fhir-canonical-cache"
}

/// Create a development configuration for testing
pub fn development_config() -> ManagerConfig {
  ManagerConfig(
    cache_dir: "./.fhir-dev-cache",
    registry_url: "https://fs.get-ig.org/pkgs/",
    auth_token: option.None,
    max_cache_size: 100,
    cache_ttl_hours: 1,
    parallel_downloads: 2,
  )
}

/// Create a production configuration with sensible defaults
pub fn production_config(cache_dir: String) -> Result(ManagerConfig, CanonicalManagerError) {
  new_builder()
    |> with_cache_dir(cache_dir)
    |> with_registry_url("https://fs.get-ig.org/pkgs/")
    |> with_max_cache_size(5000)
    |> with_cache_ttl_hours(168) // 1 week
    |> with_parallel_downloads(10)
    |> build()
}

/// Validate an existing configuration
pub fn validate_config(config: ManagerConfig) -> Result(Nil, CanonicalManagerError) {
  use _ <- result.try(validate_cache_dir(config.cache_dir))
  use _ <- result.try(validate_registry_url(config.registry_url))
  use _ <- result.try(validate_cache_size(config.max_cache_size))
  use _ <- result.try(validate_cache_ttl(config.cache_ttl_hours))
  use _ <- result.try(validate_parallel_downloads(config.parallel_downloads))
  
  case config.auth_token {
    option.Some(token) -> validate_auth_token(token)
    option.None -> Ok(Nil)
  }
}