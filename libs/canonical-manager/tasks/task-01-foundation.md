# Task 01: Canonical Manager Foundation

## 🎯 Objective
Implement the foundational types, configuration system, and error handling for the canonical manager library.

## 📋 Requirements

### 1. Core Types
```gleam
pub type CanonicalManager {
  CanonicalManager(
    config: ManagerConfig,
    storage: StorageManager,
    registry_client: RegistryClient,
    resolver_cache: ResolverCache,
  )
}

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

pub type PackageInfo {
  PackageInfo(
    id: String,
    version: String,
    name: String,
    description: Option(String),
    dependencies: List(PackageDependency),
    canonical_base: Option(String),
  )
}

pub type PackageDependency {
  PackageDependency(
    id: String,
    version: String,
  )
}
```

### 2. Configuration Management
```gleam
pub fn load_config() -> Result(ManagerConfig, ConfigError)
pub fn load_config_from_file(path: String) -> Result(ManagerConfig, ConfigError)
pub fn validate_config(config: ManagerConfig) -> Result(Nil, ConfigError)
pub fn default_config() -> ManagerConfig
```

### 3. Error Handling
```gleam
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
}

pub fn format_error(error: CanonicalManagerError) -> String
pub fn error_to_string(error: CanonicalManagerError) -> String
```

### 4. Manager Initialization
```gleam
pub fn new(config: ManagerConfig) -> Result(CanonicalManager, CanonicalManagerError)
pub fn with_default_config() -> Result(CanonicalManager, CanonicalManagerError)
pub fn with_cache_dir(cache_dir: String) -> Result(CanonicalManager, CanonicalManagerError)
```

## 🧪 Testing Requirements

### Configuration Tests
```gleam
pub fn load_default_config_test() {
  let config = default_config()
  config.cache_dir |> should.equal("~/.fhir-canonical-cache")
  config.registry_url |> should.equal("https://packages.fhir.org")
}

pub fn validate_config_test() {
  let valid_config = ManagerConfig(
    cache_dir: "/tmp/cache",
    registry_url: "https://packages.fhir.org",
    auth_token: option.None,
    max_cache_size: 1000,
    cache_ttl_hours: 24,
    parallel_downloads: 5,
  )
  
  validate_config(valid_config)
  |> should.be_ok
}
```

### Error Handling Tests
```gleam
pub fn format_error_test() {
  let error = PackageNotFound("hl7.fhir.us.core")
  format_error(error)
  |> should.equal("Package not found: hl7.fhir.us.core")
}
```

## 📁 Files to Create
- `src/types.gleam` - Core types and data structures
- `src/config.gleam` - Configuration management
- `src/error.gleam` - Error types and handling
- `src/manager.gleam` - Main manager initialization
- `test/config_test.gleam` - Configuration tests
- `test/error_test.gleam` - Error handling tests

## 🔗 Dependencies
- `gleam/json` for JSON handling
- `gleam/dict` for data structures
- `gleam/option` for optional values
- `gleam/result` for error handling

## ✅ Success Criteria
- [ ] All core types defined and documented
- [ ] Configuration system working with validation
- [ ] Comprehensive error handling implemented
- [ ] Manager initialization functional
- [ ] All tests passing
- [ ] Clean separation for future repository migration

## 📊 Validation
- Configuration loads from default locations
- Error messages are clear and actionable
- Manager can be initialized with various configurations
- All core types serialize/deserialize correctly