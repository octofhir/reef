/// Storage manager implementation
/// 
/// This module provides the main storage interface that combines in-memory
/// LRU caching with persistent disk storage and compression.

import gleam/dict
import gleam/result
import gleam/option.{type Option}
import gleam/string
import gleam/int
import gleam/list
import types.{type FhirResource, type StorageManager, StorageManager}
import error.{
  type CanonicalManagerError,
  storage_error,
  io_error,
  cache_error,
}
import lru_cache.{type LruCache}
import binary
import disk_io

/// Storage configuration
pub type StorageConfig {
  StorageConfig(
    cache_dir: String,
    max_cache_size: Int,
    max_memory_items: Int,
    compression_enabled: Bool,
    compression_algorithm: binary.CompressionAlgorithm,
    auto_cleanup_enabled: Bool,
    max_file_age_hours: Int,
  )
}

/// Storage statistics
pub type StorageStats {
  StorageStats(
    memory_cache_size: Int,
    memory_cache_capacity: Int,
    disk_cache_files: Int,
    total_disk_size_bytes: Int,
    cache_hit_rate: Float,
    compression_ratio: Float,
  )
}

/// Storage entry metadata
pub type StorageEntry {
  StorageEntry(
    key: String,
    resource: FhirResource,
    created_at: Int,
    accessed_at: Int,
    access_count: Int,
    compressed: Bool,
    disk_size_bytes: Int,
  )
}

/// Create a new storage manager with the given configuration
pub fn new(config: StorageConfig) -> Result(StorageManager, CanonicalManagerError) {
  // Ensure cache directory exists
  use _ <- result.try(disk_io.ensure_directory(config.cache_dir))
  
  // Create LRU cache
  let lru_cache = lru_cache.new(config.max_memory_items)
  
  Ok(StorageManager(
    cache_dir: config.cache_dir,
    max_size: config.max_cache_size,
    compression_enabled: config.compression_enabled,
    lru_cache: lru_cache,
  ))
}

/// Store a resource in the cache
pub fn store_resource(manager: StorageManager, key: String, resource: FhirResource) -> Result(StorageManager, CanonicalManagerError) {
  // Store in memory cache first
  let updated_lru = lru_cache.put(manager.lru_cache, key, resource)
  let updated_manager = StorageManager(..manager, lru_cache: updated_lru)
  
  // Store to disk asynchronously
  use _ <- result.try(store_to_disk(updated_manager, key, resource))
  
  Ok(updated_manager)
}

/// Retrieve a resource from the cache
pub fn retrieve_resource(manager: StorageManager, key: String) -> Result(#(Option(FhirResource), StorageManager), CanonicalManagerError) {
  // Try memory cache first
  let #(memory_result, updated_lru) = lru_cache.get(manager.lru_cache, key)
  let updated_manager = StorageManager(..manager, lru_cache: updated_lru)
  
  case memory_result {
    option.Some(resource) -> Ok(#(option.Some(resource), updated_manager))
    option.None -> {
      // Try disk cache
      case retrieve_from_disk(manager, key) {
        Ok(option.Some(resource)) -> {
          // Add back to memory cache
          let final_lru = lru_cache.put(updated_manager.lru_cache, key, resource)
          let final_manager = StorageManager(..updated_manager, lru_cache: final_lru)
          Ok(#(option.Some(resource), final_manager))
        }
        Ok(option.None) -> Ok(#(option.None, updated_manager))
        Error(err) -> Error(err)
      }
    }
  }
}

/// Delete a resource from the cache
pub fn delete_resource(manager: StorageManager, key: String) -> Result(StorageManager, CanonicalManagerError) {
  // Remove from memory cache
  let updated_lru = lru_cache.remove(manager.lru_cache, key)
  let updated_manager = StorageManager(..manager, lru_cache: updated_lru)
  
  // Remove from disk
  let file_path = disk_io.cache_key_to_file_path(manager.cache_dir, key)
  case disk_io.delete_file(file_path) {
    Ok(_) -> Ok(updated_manager)
    Error(_) -> Ok(updated_manager) // File might not exist, that's ok
  }
}

/// Clear all cached resources
pub fn clear_cache(manager: StorageManager) -> Result(StorageManager, CanonicalManagerError) {
  // Clear memory cache
  let cleared_lru = lru_cache.clear(manager.lru_cache)
  let updated_manager = StorageManager(..manager, lru_cache: cleared_lru)
  
  // Clear disk cache
  use file_names <- result.try(disk_io.list_directory(manager.cache_dir))
  
  let fhir_files = list.filter(file_names, fn(name) {
    string.ends_with(name, ".fhir")
  })
  
  use _ <- result.try(list.try_each(fhir_files, fn(file_name) {
    let file_path = manager.cache_dir <> "/" <> file_name
    disk_io.delete_file(file_path)
  }))
  
  Ok(updated_manager)
}

/// Get storage statistics
pub fn get_stats(manager: StorageManager) -> Result(StorageStats, CanonicalManagerError) {
  let memory_size = lru_cache.size(manager.lru_cache)
  let memory_capacity = lru_cache.capacity(manager.lru_cache)
  
  use file_names <- result.try(disk_io.list_directory(manager.cache_dir))
  let disk_files = list.filter(file_names, fn(name) {
    string.ends_with(name, ".fhir")
  })
  let disk_file_count = list.length(disk_files)
  
  use total_disk_size <- result.try(disk_io.calculate_directory_size(manager.cache_dir))
  
  Ok(StorageStats(
    memory_cache_size: memory_size,
    memory_cache_capacity: memory_capacity,
    disk_cache_files: disk_file_count,
    total_disk_size_bytes: total_disk_size,
    cache_hit_rate: calculate_hit_rate(manager),
    compression_ratio: 0.6, // Placeholder
  ))
}

/// Check if a resource exists in the cache
pub fn has_resource(manager: StorageManager, key: String) -> Bool {
  // Check memory cache first
  let #(memory_result, _) = lru_cache.get(manager.lru_cache, key)
  case memory_result {
    option.Some(_) -> True
    option.None -> {
      // Check disk cache
      let file_path = disk_io.cache_key_to_file_path(manager.cache_dir, key)
      case disk_io.file_exists(file_path) {
        Ok(exists) -> exists
        Error(_) -> False
      }
    }
  }
}

/// Get all cached resource keys
pub fn get_cached_keys(manager: StorageManager) -> Result(List(String), CanonicalManagerError) {
  // Get memory cache keys
  let memory_keys = lru_cache.keys(manager.lru_cache)
  
  // Get disk cache keys
  use file_names <- result.try(disk_io.list_directory(manager.cache_dir))
  let disk_keys = list.filter_map(file_names, fn(name) {
    case string.ends_with(name, ".fhir") {
      True -> option.Some(disk_io.file_path_to_cache_key(name))
      False -> option.None
    }
  })
  
  // Combine and deduplicate
  let all_keys = list.append(memory_keys, disk_keys)
  Ok(list.unique(all_keys))
}

/// Cleanup expired entries
pub fn cleanup_expired(manager: StorageManager, max_age_hours: Int) -> Result(#(Int, StorageManager), CanonicalManagerError) {
  let max_age_seconds = max_age_hours * 3600
  use deleted_count <- result.try(disk_io.cleanup_old_files(manager.cache_dir, max_age_seconds))
  
  // Memory cache doesn't need cleanup (LRU handles it automatically)
  Ok(#(deleted_count, manager))
}

/// Preload frequently accessed resources into memory
pub fn preload_frequent_resources(manager: StorageManager, max_count: Int) -> Result(StorageManager, CanonicalManagerError) {
  use file_names <- result.try(disk_io.list_directory(manager.cache_dir))
  
  // Get file info for all cache files
  let fhir_files = list.filter(file_names, fn(name) {
    string.ends_with(name, ".fhir")
  })
  
  use file_infos <- result.try(list.try_map(fhir_files, fn(name) {
    let path = manager.cache_dir <> "/" <> name
    disk_io.get_file_info(path)
  }))
  
  // Sort by modification time (most recent first)
  let sorted_files = list.sort(file_infos, fn(a, b) {
    int.compare(b.modified_timestamp, a.modified_timestamp)
  })
  
  // Take top N files
  let files_to_preload = list.take(sorted_files, max_count)
  
  // Load into memory cache
  list.try_fold(files_to_preload, manager, fn(acc_manager, file_info) {
    let key = disk_io.file_path_to_cache_key(file_info.path)
    case retrieve_from_disk(acc_manager, key) {
      Ok(option.Some(resource)) -> {
        let updated_lru = lru_cache.put(acc_manager.lru_cache, key, resource)
        Ok(StorageManager(..acc_manager, lru_cache: updated_lru))
      }
      _ -> Ok(acc_manager)
    }
  })
}

/// Private helper functions

fn store_to_disk(manager: StorageManager, key: String, resource: FhirResource) -> Result(Nil, CanonicalManagerError) {
  let file_path = disk_io.cache_key_to_file_path(manager.cache_dir, key)
  
  // Serialize resource
  use binary_data <- result.try(case manager.compression_enabled {
    True -> binary.serialize_resource_compressed(resource, binary.Gzip)
    False -> binary.serialize_resource(resource)
  })
  
  // Write to disk atomically
  disk_io.atomic_write(file_path, binary_data)
}

fn retrieve_from_disk(manager: StorageManager, key: String) -> Result(Option(FhirResource), CanonicalManagerError) {
  let file_path = disk_io.cache_key_to_file_path(manager.cache_dir, key)
  
  case disk_io.file_exists(file_path) {
    Ok(True) -> {
      case disk_io.read_file(file_path) {
        Ok(binary_data) -> {
          case binary.deserialize_resource(binary_data) {
            Ok(resource) -> Ok(option.Some(resource))
            Error(err) -> Error(err)
          }
        }
        Error(err) -> Error(err)
      }
    }
    Ok(False) -> Ok(option.None)
    Error(err) -> Error(err)
  }
}

fn calculate_hit_rate(manager: StorageManager) -> Float {
  // Placeholder implementation - in practice would track hits/misses
  let memory_size = lru_cache.size(manager.lru_cache)
  let memory_capacity = lru_cache.capacity(manager.lru_cache)
  
  case memory_capacity {
    0 -> 0.0
    _ -> int.to_float(memory_size) /. int.to_float(memory_capacity)
  }
}

/// Configuration helpers

pub fn default_storage_config(cache_dir: String) -> StorageConfig {
  StorageConfig(
    cache_dir: cache_dir,
    max_cache_size: 1000,
    max_memory_items: 100,
    compression_enabled: True,
    compression_algorithm: binary.Gzip,
    auto_cleanup_enabled: True,
    max_file_age_hours: 168, // 1 week
  )
}

pub fn development_storage_config(cache_dir: String) -> StorageConfig {
  StorageConfig(
    cache_dir: cache_dir,
    max_cache_size: 50,
    max_memory_items: 10,
    compression_enabled: False,
    compression_algorithm: binary.None,
    auto_cleanup_enabled: False,
    max_file_age_hours: 1,
  )
}