# Task 03: Registry Integration

## 🎯 Objective
Implement FHIR package registry integration with authentication, package discovery, and download capabilities.

## 📋 Requirements

### 1. Registry Client
```gleam
pub type RegistryClient {
  RegistryClient(
    base_url: String,
    auth_token: Option(String),
    user_agent: String,
    timeout_ms: Int,
    retry_attempts: Int,
  )
}

pub type RegistryResponse(t) {
  RegistryResponse(
    status: Int,
    headers: Dict(String, String),
    data: t,
  )
}

pub fn new_registry_client(config: RegistryConfig) -> Result(RegistryClient, RegistryError)
pub fn authenticate(client: RegistryClient, token: String) -> RegistryClient
```

### 2. Package Discovery
```gleam
pub type PackageSearchRequest {
  PackageSearchRequest(
    query: Option(String),
    canonical_base: Option(String),
    fhir_version: Option(String),
    package_type: Option(String),
    limit: Option(Int),
    offset: Option(Int),
  )
}

pub type PackageSearchResult {
  PackageSearchResult(
    total: Int,
    packages: List(PackageInfo),
    next_url: Option(String),
  )
}

pub fn search_packages(client: RegistryClient, request: PackageSearchRequest) -> Result(PackageSearchResult, RegistryError)
pub fn get_package_info(client: RegistryClient, package_id: String) -> Result(PackageInfo, RegistryError)
pub fn list_package_versions(client: RegistryClient, package_id: String) -> Result(List(String), RegistryError)
```

### 3. Package Download
```gleam
pub type DownloadProgress {
  DownloadProgress(
    package_id: String,
    version: String,
    bytes_downloaded: Int,
    total_bytes: Option(Int),
    percentage: Option(Float),
  )
}

pub type DownloadResult {
  DownloadResult(
    package_info: PackageInfo,
    content: BitArray,
    manifest: PackageManifest,
  )
}

pub fn download_package(
  client: RegistryClient, 
  package_id: String, 
  version: String,
  progress_callback: Option(fn(DownloadProgress) -> Nil)
) -> Result(DownloadResult, RegistryError)

pub fn download_package_parallel(
  client: RegistryClient,
  packages: List(#(String, String)),
  max_concurrent: Int
) -> Result(List(DownloadResult), RegistryError)
```

### 4. Package Manifest Processing
```gleam
pub type PackageManifest {
  PackageManifest(
    name: String,
    version: String,
    canonical: Option(String),
    description: Option(String),
    dependencies: List(PackageDependency),
    files: List(ManifestFile),
    fhir_versions: List(String),
  )
}

pub type ManifestFile {
  ManifestFile(
    name: String,
    description: Option(String),
    resource_type: Option(String),
    generate: Bool,
  )
}

pub fn parse_manifest(content: BitArray) -> Result(PackageManifest, ManifestError)
pub fn extract_package_resources(content: BitArray, manifest: PackageManifest) -> Result(List(FhirResource), ExtractionError)
```

### 5. Authentication and Authorization
```gleam
pub type AuthConfig {
  AuthConfig(
    token_type: TokenType,
    token_value: String,
    refresh_url: Option(String),
    scopes: List(String),
  )
}

pub type TokenType {
  Bearer
  ApiKey
  Basic
}

pub fn validate_auth_token(client: RegistryClient) -> Result(Bool, AuthError)
pub fn refresh_auth_token(client: RegistryClient, refresh_config: AuthConfig) -> Result(String, AuthError)
```

## 🧪 Testing Requirements

### Registry Client Tests
```gleam
pub fn registry_client_creation_test() {
  let config = RegistryConfig(
    base_url: "https://packages.fhir.org",
    timeout_ms: 30000,
    retry_attempts: 3,
  )
  
  new_registry_client(config)
  |> should.be_ok
}

pub fn package_search_test() {
  let client = create_test_client()
  let request = PackageSearchRequest(
    query: option.Some("us-core"),
    fhir_version: option.Some("4.0.1"),
    limit: option.Some(10),
    ..default_search_request()
  )
  
  search_packages(client, request)
  |> should.be_ok
}
```

### Package Download Tests
```gleam
pub fn download_package_test() {
  let client = create_test_client()
  let progress_callback = fn(progress) {
    io.println("Downloaded: " <> int.to_string(progress.bytes_downloaded) <> " bytes")
  }
  
  download_package(client, "hl7.fhir.r4.core", "4.0.1", option.Some(progress_callback))
  |> should.be_ok
}

pub fn parallel_download_test() {
  let client = create_test_client()
  let packages = [
    #("hl7.fhir.r4.core", "4.0.1"),
    #("hl7.fhir.us.core", "6.1.0"),
  ]
  
  download_package_parallel(client, packages, 2)
  |> should.be_ok
  |> list.length
  |> should.equal(2)
}
```

### Manifest Processing Tests
```gleam
pub fn parse_manifest_test() {
  let manifest_json = "{\"name\": \"test-package\", \"version\": \"1.0.0\"}"
  let manifest_data = bit_array.from_string(manifest_json)
  
  parse_manifest(manifest_data)
  |> should.be_ok
  |> fn(manifest) { manifest.name |> should.equal("test-package") }
}
```

## 📁 Files to Create
- `src/registry.gleam` - Main registry client implementation
- `src/download.gleam` - Package download functionality
- `src/manifest.gleam` - Package manifest processing
- `src/auth.gleam` - Authentication and authorization
- `test/registry_test.gleam` - Registry client tests
- `test/download_test.gleam` - Download functionality tests
- `test/manifest_test.gleam` - Manifest processing tests

## 🔗 Dependencies
- HTTP client library (platform dependent)
- `gleam/json` for JSON parsing
- `gleam/uri` for URL handling
- `gleam/http` for HTTP operations
- Compression library for package extraction

## ✅ Success Criteria
- [ ] Registry client connects to standard FHIR registries
- [ ] Package search and discovery working
- [ ] Package download with progress tracking
- [ ] Parallel downloads for efficiency
- [ ] Manifest parsing and resource extraction
- [ ] Authentication support for private registries
- [ ] Error handling for network failures
- [ ] Retry logic for transient failures

## 📊 Performance Goals
- Package search results in < 2 seconds
- Download progress updates every 100KB
- Parallel downloads improve total time by 60%+
- Manifest parsing in < 10ms for typical packages
- Network timeout handling prevents hanging
- Retry logic handles transient network issues