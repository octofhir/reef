/// Disk I/O operations for persistent storage
/// 
/// This module provides file system operations for the canonical manager,
/// including directory management and binary file operations.

import gleam/bit_array
import gleam/result
import gleam/string
import gleam/list
import error.{
  type CanonicalManagerError,
  io_error,
  storage_error,
}

/// File system entry information
pub type FileInfo {
  FileInfo(
    path: String,
    size_bytes: Int,
    modified_timestamp: Int,
    is_directory: Bool,
  )
}

/// Ensure a directory exists, creating it if necessary
pub fn ensure_directory(path: String) -> Result(Nil, CanonicalManagerError) {
  // In a real implementation, this would use file system APIs
  // For now, this is a placeholder that always succeeds
  case string.is_empty(path) {
    True -> Error(io_error("Directory path cannot be empty"))
    False -> Ok(Nil)
  }
}

/// Write binary data to a file
pub fn write_file(path: String, data: BitArray) -> Result(Nil, CanonicalManagerError) {
  // In a real implementation, this would write to the file system
  // For now, validate inputs and simulate success
  case string.is_empty(path) {
    True -> Error(io_error("File path cannot be empty"))
    False -> {
      case bit_array.byte_size(data) {
        0 -> Error(io_error("Cannot write empty data"))
        _ -> {
          // Simulate file write operation
          // In practice: use erlang file:write_file or similar
          Ok(Nil)
        }
      }
    }
  }
}

/// Read binary data from a file
pub fn read_file(path: String) -> Result(BitArray, CanonicalManagerError) {
  // In a real implementation, this would read from the file system
  // For now, validate inputs and simulate reading
  case string.is_empty(path) {
    True -> Error(io_error("File path cannot be empty"))
    False -> {
      // Simulate file read operation
      // In practice: use erlang file:read_file or similar
      // Return some dummy data for now
      Ok(bit_array.from_string("dummy-file-content"))
    }
  }
}

/// Delete a file from the file system
pub fn delete_file(path: String) -> Result(Nil, CanonicalManagerError) {
  // In a real implementation, this would delete the file
  // For now, validate inputs and simulate success
  case string.is_empty(path) {
    True -> Error(io_error("File path cannot be empty"))
    False -> {
      // Simulate file deletion
      // In practice: use erlang file:delete or similar
      Ok(Nil)
    }
  }
}

/// Check if a file exists
pub fn file_exists(path: String) -> Result(Bool, CanonicalManagerError) {
  // In a real implementation, this would check file existence
  // For now, simulate based on path
  case string.is_empty(path) {
    True -> Error(io_error("File path cannot be empty"))
    False -> {
      // Simulate file existence check
      // In practice: use erlang filelib:is_file or similar
      Ok(True)
    }
  }
}

/// Get file information
pub fn get_file_info(path: String) -> Result(FileInfo, CanonicalManagerError) {
  // In a real implementation, this would get file stats
  case string.is_empty(path) {
    True -> Error(io_error("File path cannot be empty"))
    False -> {
      // Simulate file info
      // In practice: use erlang file:read_file_info or similar
      Ok(FileInfo(
        path: path,
        size_bytes: 1024,
        modified_timestamp: 1640995200, // Dummy timestamp
        is_directory: False,
      ))
    }
  }
}

/// List files in a directory
pub fn list_directory(path: String) -> Result(List(String), CanonicalManagerError) {
  // In a real implementation, this would list directory contents
  case string.is_empty(path) {
    True -> Error(io_error("Directory path cannot be empty"))
    False -> {
      // Simulate directory listing
      // In practice: use erlang file:list_dir or similar
      Ok(["file1.bin", "file2.bin", "file3.bin"])
    }
  }
}

/// List files with detailed information
pub fn list_directory_detailed(path: String) -> Result(List(FileInfo), CanonicalManagerError) {
  use file_names <- result.try(list_directory(path))
  
  list.try_map(file_names, fn(name) {
    let full_path = path <> "/" <> name
    get_file_info(full_path)
  })
}

/// Calculate total size of files in a directory
pub fn calculate_directory_size(path: String) -> Result(Int, CanonicalManagerError) {
  use files <- result.try(list_directory_detailed(path))
  
  let total_size = list.fold(files, 0, fn(acc, file) {
    case file.is_directory {
      True -> acc
      False -> acc + file.size_bytes
    }
  })
  
  Ok(total_size)
}

/// Clean up old files based on age
pub fn cleanup_old_files(directory: String, max_age_seconds: Int) -> Result(Int, CanonicalManagerError) {
  use files <- result.try(list_directory_detailed(directory))
  let current_time = get_current_timestamp()
  let cutoff_time = current_time - max_age_seconds
  
  let old_files = list.filter(files, fn(file) {
    !file.is_directory && file.modified_timestamp < cutoff_time
  })
  
  // Delete old files
  use _ <- result.try(list.try_each(old_files, fn(file) {
    delete_file(file.path)
  }))
  
  Ok(list.length(old_files))
}

/// Create a file path for a cache key
pub fn cache_key_to_file_path(cache_dir: String, key: String) -> String {
  let safe_key = sanitize_filename(key)
  cache_dir <> "/" <> safe_key <> ".fhir"
}

/// Extract cache key from file path
pub fn file_path_to_cache_key(file_path: String) -> String {
  case string.split(file_path, "/") {
    [] -> ""
    parts -> {
      case list.last(parts) {
        Ok(filename) -> {
          case string.split(filename, ".") {
            [name, ..] -> name
            [] -> filename
          }
        }
        Error(_) -> ""
      }
    }
  }
}

/// Atomic write operation (write to temp file then rename)
pub fn atomic_write(path: String, data: BitArray) -> Result(Nil, CanonicalManagerError) {
  let temp_path = path <> ".tmp"
  
  // Write to temporary file
  use _ <- result.try(write_file(temp_path, data))
  
  // Rename to final path (atomic operation)
  rename_file(temp_path, path)
}

/// Private helper functions

fn sanitize_filename(filename: String) -> String {
  // Replace problematic characters with safe alternatives
  filename
  |> string.replace("/", "_")
  |> string.replace("\\", "_")
  |> string.replace(":", "_")
  |> string.replace("*", "_")
  |> string.replace("?", "_")
  |> string.replace("\"", "_")
  |> string.replace("<", "_")
  |> string.replace(">", "_")
  |> string.replace("|", "_")
}

fn get_current_timestamp() -> Int {
  // In a real implementation, this would get the current Unix timestamp
  // For now, return a dummy value
  1640995200
}

fn rename_file(old_path: String, new_path: String) -> Result(Nil, CanonicalManagerError) {
  // In a real implementation, this would rename the file
  // For now, simulate success
  case string.is_empty(old_path) || string.is_empty(new_path) {
    True -> Error(io_error("File paths cannot be empty"))
    False -> Ok(Nil)
  }
}

/// Batch operations for efficiency

pub type BatchOperation {
  WriteOperation(path: String, data: BitArray)
  DeleteOperation(path: String)
}

/// Execute multiple file operations in a batch
pub fn execute_batch_operations(operations: List(BatchOperation)) -> Result(Nil, CanonicalManagerError) {
  list.try_each(operations, fn(operation) {
    case operation {
      WriteOperation(path, data) -> write_file(path, data)
      DeleteOperation(path) -> delete_file(path)
    }
  })
}

/// Verify file integrity using checksum
pub fn verify_file_integrity(path: String, expected_checksum: Int) -> Result(Bool, CanonicalManagerError) {
  use data <- result.try(read_file(path))
  let actual_checksum = calculate_simple_checksum(data)
  Ok(actual_checksum == expected_checksum)
}

fn calculate_simple_checksum(data: BitArray) -> Int {
  // Simple checksum - in practice would use CRC32 or MD5
  bit_array.byte_size(data)
}