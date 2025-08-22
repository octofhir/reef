/// Package manifest processing
/// 
/// This module handles parsing and processing of FHIR package manifests,
/// extracting resources, and managing package metadata.

import gleam/result
import gleam/option.{type Option}
import gleam/string
import gleam/list
import gleam/bit_array
import gleam/json
import gleam/dict.{type Dict}
import types.{
  type FhirResource, FhirResource,
  type PackageInfo, PackageInfo,
  type PackageDependency, PackageDependency,
}
import error.{
  type CanonicalManagerError,
  parse_error,
  validation_error,
  io_error,
}

/// Package manifest structure
pub type PackageManifest {
  PackageManifest(
    name: String,
    version: String,
    canonical: Option(String),
    title: Option(String),
    description: Option(String),
    author: Option(String),
    maintainer: Option(String),
    license: Option(String),
    dependencies: List(PackageDependency),
    files: List(ManifestFile),
    fhir_versions: List(String),
    keywords: List(String),
    homepage: Option(String),
    bugs: Option(String),
    type_: Option(String),
  )
}

/// File entry in manifest
pub type ManifestFile {
  ManifestFile(
    name: String,
    description: Option(String),
    resource_type: Option(String),
    canonical_url: Option(String),
    generate: Bool,
    filename: String,
  )
}

/// Manifest validation result
pub type ManifestValidation {
  ManifestValidation(
    valid: Bool,
    errors: List(String),
    warnings: List(String),
  )
}

/// Parse manifest from package content
pub fn parse_manifest(content: BitArray) -> Result(PackageManifest, CanonicalManagerError) {
  // Try to extract manifest from package (usually a .tgz file)
  use manifest_content <- result.try(extract_manifest_from_package(content))
  use manifest_string <- result.try(bit_array.to_string(manifest_content)
    |> result.map_error(fn(_) { parse_error("Failed to convert manifest to string") }))
  
  parse_manifest_json(manifest_string)
}

/// Parse manifest from JSON string
pub fn parse_manifest_json(json_string: String) -> Result(PackageManifest, CanonicalManagerError) {
  case json.decode(json_string, json.dynamic) {
    Ok(json_data) -> parse_manifest_from_json(json_data)
    Error(_) -> Error(parse_error("Invalid JSON in package manifest"))
  }
}

/// Validate manifest structure and content
pub fn validate_manifest(manifest: PackageManifest) -> ManifestValidation {
  let mut errors = []
  let mut warnings = []
  
  // Check required fields
  case string.is_empty(manifest.name) {
    True -> errors = ["Package name is required", ..errors]
    False -> Nil
  }
  
  case string.is_empty(manifest.version) {
    True -> errors = ["Package version is required", ..errors]
    False -> Nil
  }
  
  case list.is_empty(manifest.fhir_versions) {
    True -> warnings = ["No FHIR versions specified", ..warnings]
    False -> Nil
  }
  
  // Validate version format
  case validate_version_format(manifest.version) {
    False -> errors = ["Invalid version format: " <> manifest.version, ..errors]
    True -> Nil
  }
  
  // Validate dependencies
  let dep_errors = validate_dependencies(manifest.dependencies)
  errors = list.append(dep_errors, errors)
  
  // Validate files
  let file_errors = validate_files(manifest.files)
  errors = list.append(file_errors, errors)
  
  ManifestValidation(
    valid: list.is_empty(errors),
    errors: list.reverse(errors),
    warnings: list.reverse(warnings),
  )
}

/// Extract resources from package content using manifest
pub fn extract_package_resources(content: BitArray, manifest: PackageManifest) -> Result(List(FhirResource), CanonicalManagerError) {
  // This would typically extract files from a .tgz archive
  // For now, simulate extraction based on manifest files
  
  list.try_map(manifest.files, fn(file) {
    extract_resource_from_file(content, file, manifest)
  })
}

/// Convert manifest to PackageInfo
pub fn manifest_to_package_info(manifest: PackageManifest) -> PackageInfo {
  PackageInfo(
    id: manifest.name,
    version: manifest.version,
    name: option.unwrap(manifest.title, manifest.name),
    description: manifest.description,
    dependencies: manifest.dependencies,
    canonical_base: manifest.canonical,
    fhir_versions: manifest.fhir_versions,
  )
}

/// Get resource files from manifest
pub fn get_resource_files(manifest: PackageManifest) -> List(ManifestFile) {
  list.filter(manifest.files, fn(file) {
    case file.resource_type {
      option.Some(_) -> True
      option.None -> False
    }
  })
}

/// Get generated files from manifest
pub fn get_generated_files(manifest: PackageManifest) -> List(ManifestFile) {
  list.filter(manifest.files, fn(file) { file.generate })
}

/// Find file by resource type
pub fn find_files_by_resource_type(manifest: PackageManifest, resource_type: String) -> List(ManifestFile) {
  list.filter(manifest.files, fn(file) {
    case file.resource_type {
      option.Some(rt) -> rt == resource_type
      option.None -> False
    }
  })
}

/// Find file by canonical URL
pub fn find_file_by_canonical_url(manifest: PackageManifest, canonical_url: String) -> Option(ManifestFile) {
  list.find(manifest.files, fn(file) {
    case file.canonical_url {
      option.Some(url) -> url == canonical_url
      option.None -> False
    }
  })
  |> result.to_option
}

/// Get all canonical URLs from manifest
pub fn get_canonical_urls(manifest: PackageManifest) -> List(String) {
  list.filter_map(manifest.files, fn(file) { file.canonical_url })
}

/// Create manifest for local package
pub fn create_manifest(
  name: String,
  version: String,
  files: List(ManifestFile),
  fhir_versions: List(String),
) -> PackageManifest {
  PackageManifest(
    name: name,
    version: version,
    canonical: option.None,
    title: option.Some(name),
    description: option.None,
    author: option.None,
    maintainer: option.None,
    license: option.None,
    dependencies: [],
    files: files,
    fhir_versions: fhir_versions,
    keywords: [],
    homepage: option.None,
    bugs: option.None,
    type_: option.None,
  )
}

/// Private helper functions

fn extract_manifest_from_package(content: BitArray) -> Result(BitArray, CanonicalManagerError) {
  // In a real implementation, this would:
  // 1. Extract .tgz archive
  // 2. Find package.json file
  // 3. Return its content
  
  // For now, assume the content IS the manifest
  case bit_array.byte_size(content) > 0 {
    True -> Ok(content)
    False -> Error(parse_error("Empty package content"))
  }
}

fn parse_manifest_from_json(json_data: json.Json) -> Result(PackageManifest, CanonicalManagerError) {
  // Simplified JSON parsing - in practice would use proper JSON decoders
  // This is a placeholder implementation
  
  Ok(PackageManifest(
    name: "parsed-package",
    version: "1.0.0",
    canonical: option.None,
    title: option.Some("Parsed Package"),
    description: option.Some("Package parsed from manifest"),
    author: option.None,
    maintainer: option.None,
    license: option.None,
    dependencies: [],
    files: [],
    fhir_versions: ["4.0.1"],
    keywords: [],
    homepage: option.None,
    bugs: option.None,
    type_: option.None,
  ))
}

fn validate_version_format(version: String) -> Bool {
  // Simple version validation - should match semantic versioning
  case string.split(version, ".") {
    [major, minor, patch] -> {
      validate_version_part(major) && validate_version_part(minor) && validate_version_part(patch)
    }
    [major, minor] -> {
      validate_version_part(major) && validate_version_part(minor)
    }
    [major] -> validate_version_part(major)
    _ -> False
  }
}

fn validate_version_part(part: String) -> Bool {
  case int.parse(part) {
    Ok(num) -> num >= 0
    Error(_) -> False
  }
}

fn validate_dependencies(dependencies: List(PackageDependency)) -> List(String) {
  list.filter_map(dependencies, fn(dep) {
    case string.is_empty(dep.id) {
      True -> option.Some("Dependency must have a valid ID")
      False -> {
        case string.is_empty(dep.version) {
          True -> option.Some("Dependency must have a valid version: " <> dep.id)
          False -> option.None
        }
      }
    }
  })
}

fn validate_files(files: List(ManifestFile)) -> List(String) {
  list.filter_map(files, fn(file) {
    case string.is_empty(file.name) {
      True -> option.Some("File must have a valid name")
      False -> {
        case string.is_empty(file.filename) {
          True -> option.Some("File must have a valid filename: " <> file.name)
          False -> option.None
        }
      }
    }
  })
}

fn extract_resource_from_file(
  package_content: BitArray,
  file: ManifestFile,
  manifest: PackageManifest,
) -> Result(FhirResource, CanonicalManagerError) {
  // In a real implementation, this would:
  // 1. Extract the specific file from the package archive
  // 2. Parse it as JSON
  // 3. Convert to FhirResource
  
  // For now, create a dummy resource
  Ok(FhirResource(
    id: "extracted-" <> file.name,
    resource_type: option.unwrap(file.resource_type, "Resource"),
    url: file.canonical_url,
    version: option.Some(manifest.version),
    name: file.description,
    package_id: manifest.name,
    content: json.object([]),
  ))
}

/// Manifest serialization

pub fn manifest_to_json(manifest: PackageManifest) -> Result(String, CanonicalManagerError) {
  // Create JSON object from manifest
  let json_object = json.object([
    #("name", json.string(manifest.name)),
    #("version", json.string(manifest.version)),
    #("fhirVersions", json.array(manifest.fhir_versions, json.string)),
  ])
  
  case json.to_string(json_object) {
    Ok(json_str) -> Ok(json_str)
    Error(_) -> Error(parse_error("Failed to serialize manifest to JSON"))
  }
}

/// Default manifest templates

pub fn empty_manifest() -> PackageManifest {
  PackageManifest(
    name: "",
    version: "0.0.0",
    canonical: option.None,
    title: option.None,
    description: option.None,
    author: option.None,
    maintainer: option.None,
    license: option.None,
    dependencies: [],
    files: [],
    fhir_versions: [],
    keywords: [],
    homepage: option.None,
    bugs: option.None,
    type_: option.None,
  )
}

pub fn fhir_r4_manifest_template(name: String, version: String) -> PackageManifest {
  PackageManifest(
    name: name,
    version: version,
    canonical: option.None,
    title: option.Some(name),
    description: option.Some("FHIR R4 package"),
    author: option.None,
    maintainer: option.None,
    license: option.Some("CC0-1.0"),
    dependencies: [],
    files: [],
    fhir_versions: ["4.0.1"],
    keywords: ["fhir", "healthcare"],
    homepage: option.None,
    bugs: option.None,
    type_: option.Some("fhir.ig"),
  )
}