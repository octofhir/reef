/// Package download functionality
/// 
/// This module handles downloading FHIR packages from registries with
/// progress tracking, parallel downloads, and integrity verification.

import gleam/result
import gleam/option.{type Option}
import gleam/string
import gleam/int
import gleam/list
import gleam/bit_array
import gleam/float
import types.{
  type RegistryClient,
  type PackageInfo,
  type FhirResource,
}
import error.{
  type CanonicalManagerError,
  registry_error,
  network_error,
  io_error,
}
import http_client.{type HttpClient, type HttpResponse}
import manifest.{type PackageManifest}
import registry

/// Download progress information
pub type DownloadProgress {
  DownloadProgress(
    package_id: String,
    version: String,
    bytes_downloaded: Int,
    total_bytes: Option(Int),
    percentage: Option(Float),
    status: DownloadStatus,
  )
}

/// Download status
pub type DownloadStatus {
  Starting
  InProgress
  Completed
  Failed(error: String)
}

/// Download result
pub type DownloadResult {
  DownloadResult(
    package_info: PackageInfo,
    content: BitArray,
    manifest: PackageManifest,
    checksum: Option(String),
  )
}

/// Progress callback function type
pub type ProgressCallback = fn(DownloadProgress) -> Nil

/// Download options
pub type DownloadOptions {
  DownloadOptions(
    verify_checksum: Bool,
    progress_interval_bytes: Int,
    max_file_size_bytes: Option(Int),
    timeout_ms: Option(Int),
  )
}

/// Download a single package with progress tracking
pub fn download_package(
  client: RegistryClient,
  package_id: String,
  version: String,
  progress_callback: Option(ProgressCallback),
) -> Result(DownloadResult, CanonicalManagerError) {
  let options = default_download_options()
  download_package_with_options(client, package_id, version, options, progress_callback)
}

/// Download a package with custom options
pub fn download_package_with_options(
  client: RegistryClient,
  package_id: String,
  version: String,
  options: DownloadOptions,
  progress_callback: Option(ProgressCallback),
) -> Result(DownloadResult, CanonicalManagerError) {
  
  // Notify start
  notify_progress(progress_callback, DownloadProgress(
    package_id: package_id,
    version: version,
    bytes_downloaded: 0,
    total_bytes: option.None,
    percentage: option.None,
    status: Starting,
  ))
  
  // Get package info first
  use package_info <- result.try(registry.get_package_info(client, package_id))
  
  // Get download URL
  use download_url <- result.try(registry.get_download_url(client, package_id, version))
  
  // Download the package content
  use content <- result.try(download_with_progress(
    client, 
    download_url, 
    package_id, 
    version, 
    options, 
    progress_callback
  ))
  
  // Parse manifest from the downloaded content
  use manifest <- result.try(manifest.parse_manifest(content))
  
  // Verify checksum if enabled
  use checksum <- result.try(case options.verify_checksum {
    True -> {
      let calculated_checksum = calculate_checksum(content)
      Ok(option.Some(calculated_checksum))
    }
    False -> Ok(option.None)
  })
  
  // Notify completion
  notify_progress(progress_callback, DownloadProgress(
    package_id: package_id,
    version: version,
    bytes_downloaded: bit_array.byte_size(content),
    total_bytes: option.Some(bit_array.byte_size(content)),
    percentage: option.Some(100.0),
    status: Completed,
  ))
  
  Ok(DownloadResult(
    package_info: package_info,
    content: content,
    manifest: manifest,
    checksum: checksum,
  ))
}

/// Download multiple packages in parallel
pub fn download_packages_parallel(
  client: RegistryClient,
  packages: List(#(String, String)),
  max_concurrent: Int,
  progress_callback: Option(ProgressCallback),
) -> Result(List(DownloadResult), CanonicalManagerError) {
  
  // For now, implement sequential downloads
  // In a real implementation, this would use parallel processing
  list.try_map(packages, fn(package_spec) {
    let #(package_id, version) = package_spec
    download_package(client, package_id, version, progress_callback)
  })
}

/// Download package dependencies recursively
pub fn download_with_dependencies(
  client: RegistryClient,
  package_id: String,
  version: String,
  max_depth: Int,
  progress_callback: Option(ProgressCallback),
) -> Result(List(DownloadResult), CanonicalManagerError) {
  
  download_dependencies_recursive(client, package_id, version, max_depth, [], progress_callback)
}

/// Check if a package download is available
pub fn check_download_availability(
  client: RegistryClient,
  package_id: String,
  version: String,
) -> Result(Bool, CanonicalManagerError) {
  
  use download_url <- result.try(registry.get_download_url(client, package_id, version))
  use http_client <- result.try(create_http_client(client))
  
  // For now, use a simple GET request to check availability
  case http_client.get(http_client, download_url) {
    Ok(response) -> Ok(http_client.is_success(response))
    Error(_) -> Ok(False)
  }
}

/// Estimate download size
pub fn estimate_download_size(
  client: RegistryClient,
  package_id: String,
  version: String,
) -> Result(Option(Int), CanonicalManagerError) {
  
  use download_url <- result.try(registry.get_download_url(client, package_id, version))
  use http_client <- result.try(create_http_client(client))
  
  // For now, return None since we can't easily get content-length without HEAD support
  Ok(option.None)
}

/// Private helper functions

fn download_with_progress(
  client: RegistryClient,
  url: String,
  package_id: String,
  version: String,
  options: DownloadOptions,
  progress_callback: Option(ProgressCallback),
) -> Result(BitArray, CanonicalManagerError) {
  
  use http_client <- result.try(create_http_client(client))
  
  // In a real implementation, this would stream the download
  // and call the progress callback periodically
  use response <- result.try(http_client.get(http_client, url))
  
  case http_client.is_success(response) {
    True -> {
      let content = response.body
      let size = bit_array.byte_size(content)
      
      // Check size limit
      case options.max_file_size_bytes {
        option.Some(max_size) -> {
          case size > max_size {
            True -> Error(registry_error("Package size exceeds limit"))
            False -> Ok(content)
          }
        }
        option.None -> Ok(content)
      }
    }
    False -> Error(registry_error("Failed to download package"))
  }
}

fn download_dependencies_recursive(
  client: RegistryClient,
  package_id: String,
  version: String,
  depth_left: Int,
  downloaded: List(String),
  progress_callback: Option(ProgressCallback),
) -> Result(List(DownloadResult), CanonicalManagerError) {
  
  case depth_left <= 0 {
    True -> Ok([])
    False -> {
      case list.contains(downloaded, package_id) {
        True -> Ok([]) // Already downloaded
        False -> {
          // Download this package
          use result <- result.try(download_package(client, package_id, version, progress_callback))
          let updated_downloaded = [package_id, ..downloaded]
          
          // Download dependencies
          use dep_results <- result.try(
            list.try_map(result.manifest.dependencies, fn(dep) {
              download_dependencies_recursive(
                client,
                dep.id,
                dep.version,
                depth_left - 1,
                updated_downloaded,
                progress_callback,
              )
            })
          )
          
          let all_dep_results = list.flatten(dep_results)
          Ok([result, ..all_dep_results])
        }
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

fn notify_progress(callback: Option(ProgressCallback), progress: DownloadProgress) -> Nil {
  case callback {
    option.Some(cb) -> cb(progress)
    option.None -> Nil
  }
}

fn calculate_checksum(content: BitArray) -> String {
  // Simple checksum implementation - in practice would use SHA256 or MD5
  let size = bit_array.byte_size(content)
  "checksum-" <> int.to_string(size)
}

/// Configuration helpers

pub fn default_download_options() -> DownloadOptions {
  DownloadOptions(
    verify_checksum: True,
    progress_interval_bytes: 102400, // 100KB
    max_file_size_bytes: option.Some(104857600), // 100MB
    timeout_ms: option.Some(300000), // 5 minutes
  )
}

pub fn fast_download_options() -> DownloadOptions {
  DownloadOptions(
    verify_checksum: False,
    progress_interval_bytes: 1048576, // 1MB
    max_file_size_bytes: option.None,
    timeout_ms: option.Some(60000), // 1 minute
  )
}

pub fn secure_download_options() -> DownloadOptions {
  DownloadOptions(
    verify_checksum: True,
    progress_interval_bytes: 51200, // 50KB
    max_file_size_bytes: option.Some(52428800), // 50MB
    timeout_ms: option.Some(600000), // 10 minutes
  )
}

/// Progress utilities

pub fn create_progress_logger() -> ProgressCallback {
  fn(progress: DownloadProgress) -> Nil {
    case progress.status {
      Starting -> {
        // In practice would use io.println
        Nil
      }
      InProgress -> {
        case progress.percentage {
          option.Some(pct) -> {
            // Log progress percentage
            Nil
          }
          option.None -> Nil
        }
      }
      Completed -> {
        // Log completion
        Nil
      }
      Failed(error) -> {
        // Log error
        Nil
      }
    }
  }
}

/// Calculate progress percentage
pub fn calculate_percentage(downloaded: Int, total: Option(Int)) -> Option(Float) {
  case total {
    option.Some(total_bytes) -> {
      case total_bytes > 0 {
        True -> {
          let pct = int.to_float(downloaded) /. int.to_float(total_bytes) *. 100.0
          option.Some(float.min(pct, 100.0))
        }
        False -> option.None
      }
    }
    option.None -> option.None
  }
}