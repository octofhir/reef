/// Error handling for the FHIR Canonical Manager
/// 
/// This module defines comprehensive error types and formatting utilities
/// for all canonical manager operations.

import gleam/string

/// Main error type for canonical manager operations
pub type CanonicalManagerError {
  ConfigError(message: String)
  StorageError(message: String)
  RegistryError(message: String)
  ResolverError(message: String)
  PackageNotFound(package_id: String)
  ResourceNotFound(canonical_url: String)
  NetworkError(message: String)
  ValidationError(message: String)
  DependencyError(message: String)
  AuthenticationError(message: String)
  PermissionError(message: String)
  ParseError(message: String)
  IoError(message: String)
  CompressionError(message: String)
  CacheError(message: String)
}

/// Configuration-specific errors
pub type ConfigError {
  InvalidCacheDir(path: String)
  InvalidRegistryUrl(url: String)
  InvalidAuthToken(token: String)
  InvalidCacheSize(size: Int)
  MissingRequiredConfig(field: String)
  ConfigFileNotFound(path: String)
  ConfigParseError(message: String)
}

/// Storage-specific errors
pub type StorageError {
  CacheWriteError(path: String, reason: String)
  CacheReadError(path: String, reason: String)
  CacheCorrupted(path: String)
  InsufficientSpace(required: Int, available: Int)
  PermissionDenied(path: String)
  SerializationError(message: String)
}

/// Registry-specific errors
pub type RegistryError {
  RegistryUnavailable(url: String)
  PackageNotFoundInRegistry(package_id: String)
  DownloadFailed(package_id: String, reason: String)
  RegistryAuthFailed(message: String)
  InvalidPackageManifest(package_id: String, reason: String)
  RegistryTimeout(timeout_ms: Int)
}

/// Resolver-specific errors
pub type ResolverError {
  CanonicalUrlNotFound(url: String)
  AmbiguousCanonicalUrl(url: String, matches: List(String))
  InvalidCanonicalUrl(url: String)
  CircularDependency(packages: List(String))
  VersionConflict(package_id: String, versions: List(String))
}

/// Format any canonical manager error to a user-friendly string
pub fn format_error(error: CanonicalManagerError) -> String {
  case error {
    ConfigError(message) -> 
      "Configuration Error: " <> message
      
    StorageError(message) -> 
      "Storage Error: " <> message
      
    RegistryError(message) -> 
      "Registry Error: " <> message
      
    ResolverError(message) -> 
      "Resolution Error: " <> message
      
    PackageNotFound(package_id) -> 
      "Package not found: " <> package_id <> ". Check the package ID and ensure it exists in the registry."
      
    ResourceNotFound(canonical_url) -> 
      "Resource not found: " <> canonical_url <> ". The canonical URL may be incorrect or the package containing this resource may not be installed."
      
    NetworkError(message) -> 
      "Network Error: " <> message <> ". Check your internet connection and try again."
      
    ValidationError(message) -> 
      "Validation Error: " <> message
      
    DependencyError(message) -> 
      "Dependency Error: " <> message
      
    AuthenticationError(message) -> 
      "Authentication Error: " <> message <> ". Check your authentication token and permissions."
      
    PermissionError(message) -> 
      "Permission Error: " <> message
      
    ParseError(message) -> 
      "Parse Error: " <> message
      
    IoError(message) -> 
      "I/O Error: " <> message
      
    CompressionError(message) -> 
      "Compression Error: " <> message
      
    CacheError(message) -> 
      "Cache Error: " <> message
  }
}

/// Convert error to a simple string representation
pub fn error_to_string(error: CanonicalManagerError) -> String {
  case error {
    ConfigError(message) -> "config: " <> message
    StorageError(message) -> "storage: " <> message
    RegistryError(message) -> "registry: " <> message
    ResolverError(message) -> "resolver: " <> message
    PackageNotFound(package_id) -> "package_not_found: " <> package_id
    ResourceNotFound(canonical_url) -> "resource_not_found: " <> canonical_url
    NetworkError(message) -> "network: " <> message
    ValidationError(message) -> "validation: " <> message
    DependencyError(message) -> "dependency: " <> message
    AuthenticationError(message) -> "auth: " <> message
    PermissionError(message) -> "permission: " <> message
    ParseError(message) -> "parse: " <> message
    IoError(message) -> "io: " <> message
    CompressionError(message) -> "compression: " <> message
    CacheError(message) -> "cache: " <> message
  }
}

/// Check if an error is recoverable (can be retried)
pub fn is_recoverable(error: CanonicalManagerError) -> Bool {
  case error {
    NetworkError(_) -> True
    RegistryError(_) -> True
    StorageError(_) -> False  // Usually indicates a more serious issue
    ConfigError(_) -> False
    ValidationError(_) -> False
    AuthenticationError(_) -> False
    PermissionError(_) -> False
    ParseError(_) -> False
    IoError(_) -> True  // Might be temporary
    CompressionError(_) -> False
    CacheError(_) -> True
    PackageNotFound(_) -> False
    ResourceNotFound(_) -> False
    ResolverError(_) -> False
    DependencyError(_) -> False
  }
}

/// Get error severity level
pub type ErrorSeverity {
  Low      // Warning, operation can continue
  Medium   // Error, operation failed but system stable
  High     // Critical error, system may be unstable
}

pub fn get_error_severity(error: CanonicalManagerError) -> ErrorSeverity {
  case error {
    ConfigError(_) -> High
    StorageError(_) -> Medium
    RegistryError(_) -> Medium
    ResolverError(_) -> Low
    PackageNotFound(_) -> Low
    ResourceNotFound(_) -> Low
    NetworkError(_) -> Medium
    ValidationError(_) -> Low
    DependencyError(_) -> Medium
    AuthenticationError(_) -> Medium
    PermissionError(_) -> High
    ParseError(_) -> Medium
    IoError(_) -> Medium
    CompressionError(_) -> Medium
    CacheError(_) -> Low
  }
}

/// Create specific error types with context

pub fn config_error(message: String) -> CanonicalManagerError {
  ConfigError(message)
}

pub fn storage_error(message: String) -> CanonicalManagerError {
  StorageError(message)
}

pub fn registry_error(message: String) -> CanonicalManagerError {
  RegistryError(message)
}

pub fn resolver_error(message: String) -> CanonicalManagerError {
  ResolverError(message)
}

pub fn package_not_found(package_id: String) -> CanonicalManagerError {
  PackageNotFound(package_id)
}

pub fn resource_not_found(canonical_url: String) -> CanonicalManagerError {
  ResourceNotFound(canonical_url)
}

pub fn network_error(message: String) -> CanonicalManagerError {
  NetworkError(message)
}

pub fn validation_error(message: String) -> CanonicalManagerError {
  ValidationError(message)
}

pub fn dependency_error(message: String) -> CanonicalManagerError {
  DependencyError(message)
}

pub fn authentication_error(message: String) -> CanonicalManagerError {
  AuthenticationError(message)
}

pub fn permission_error(message: String) -> CanonicalManagerError {
  PermissionError(message)
}

pub fn parse_error(message: String) -> CanonicalManagerError {
  ParseError(message)
}

pub fn io_error(message: String) -> CanonicalManagerError {
  IoError(message)
}

pub fn compression_error(message: String) -> CanonicalManagerError {
  CompressionError(message)
}

pub fn cache_error(message: String) -> CanonicalManagerError {
  CacheError(message)
}