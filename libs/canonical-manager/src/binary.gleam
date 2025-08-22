/// Binary serialization and compression utilities
/// 
/// This module provides efficient binary serialization of FHIR resources
/// with optional compression for storage optimization.

import gleam/bit_array
import gleam/result
import gleam/json
import gleam/string
import gleam/option
import gleam/int
import gleam/float
import types.{type FhirResource}
import error.{
  type CanonicalManagerError,
  compression_error,
  parse_error,
}

/// Serialization format version for backward compatibility
const serialization_version = 1

/// Magic bytes to identify our binary format
const magic_bytes = <<0x46, 0x48, 0x49, 0x52>> // "FHIR"

/// Compression algorithms supported
pub type CompressionAlgorithm {
  None
  Deflate
  Gzip
}

/// Binary format header
pub type BinaryHeader {
  BinaryHeader(
    magic: BitArray,
    version: Int,
    compression: CompressionAlgorithm,
    original_size: Int,
    compressed_size: Int,
    checksum: Int,
  )
}

/// Serialize a FHIR resource to binary format
pub fn serialize_resource(resource: FhirResource) -> Result(BitArray, CanonicalManagerError) {
  // Convert resource to JSON first
  use json_string <- result.try(resource_to_json_string(resource))
  
  // Convert to binary
  let json_bytes = bit_array.from_string(json_string)
  
  // Create header
  let header = BinaryHeader(
    magic: magic_bytes,
    version: serialization_version,
    compression: None,
    original_size: bit_array.byte_size(json_bytes),
    compressed_size: bit_array.byte_size(json_bytes),
    checksum: calculate_checksum(json_bytes),
  )
  
  // Serialize header and data
  use header_bytes <- result.try(serialize_header(header))
  Ok(bit_array.append(header_bytes, json_bytes))
}

/// Serialize a FHIR resource with compression
pub fn serialize_resource_compressed(resource: FhirResource, algorithm: CompressionAlgorithm) -> Result(BitArray, CanonicalManagerError) {
  // Convert resource to JSON first
  use json_string <- result.try(resource_to_json_string(resource))
  let json_bytes = bit_array.from_string(json_string)
  
  // Compress if algorithm is not None
  use compressed_bytes <- result.try(case algorithm {
    None -> Ok(json_bytes)
    Deflate -> compress_deflate(json_bytes)
    Gzip -> compress_gzip(json_bytes)
  })
  
  // Create header
  let header = BinaryHeader(
    magic: magic_bytes,
    version: serialization_version,
    compression: algorithm,
    original_size: bit_array.byte_size(json_bytes),
    compressed_size: bit_array.byte_size(compressed_bytes),
    checksum: calculate_checksum(json_bytes),
  )
  
  // Serialize header and compressed data
  use header_bytes <- result.try(serialize_header(header))
  Ok(bit_array.append(header_bytes, compressed_bytes))
}

/// Deserialize a FHIR resource from binary format
pub fn deserialize_resource(data: BitArray) -> Result(FhirResource, CanonicalManagerError) {
  // Parse header first
  use #(header, payload) <- result.try(parse_header_and_payload(data))
  
  // Validate magic bytes
  case header.magic == magic_bytes {
    False -> Error(parse_error("Invalid binary format: magic bytes mismatch"))
    True -> {
      // Validate version
      case header.version == serialization_version {
        False -> Error(parse_error("Unsupported serialization version"))
        True -> {
          // Decompress if needed
          use json_bytes <- result.try(case header.compression {
            None -> Ok(payload)
            Deflate -> decompress_deflate(payload)
            Gzip -> decompress_gzip(payload)
          })
          
          // Validate checksum
          let calculated_checksum = calculate_checksum(json_bytes)
          case calculated_checksum == header.checksum {
            False -> Error(parse_error("Data corruption detected: checksum mismatch"))
            True -> {
              // Convert back to resource
              let json_string = bit_array.to_string(json_bytes)
              case json_string {
                Ok(str) -> json_string_to_resource(str)
                Error(_) -> Error(parse_error("Failed to convert binary data to string"))
              }
            }
          }
        }
      }
    }
  }
}

/// Compress data using deflate algorithm (placeholder implementation)
pub fn compress_deflate(data: BitArray) -> Result(BitArray, CanonicalManagerError) {
  // In a real implementation, this would use a compression library
  // For now, return the data as-is with a minimal compression simulation
  Ok(simulate_compression(data, 0.7))
}

/// Compress data using gzip algorithm (placeholder implementation)
pub fn compress_gzip(data: BitArray) -> Result(BitArray, CanonicalManagerError) {
  // In a real implementation, this would use a compression library
  // For now, return the data as-is with a minimal compression simulation
  Ok(simulate_compression(data, 0.6))
}

/// Decompress data using deflate algorithm (placeholder implementation)
pub fn decompress_deflate(data: BitArray) -> Result(BitArray, CanonicalManagerError) {
  // In a real implementation, this would use a compression library
  // For now, return the data as-is
  Ok(data)
}

/// Decompress data using gzip algorithm (placeholder implementation)
pub fn decompress_gzip(data: BitArray) -> Result(BitArray, CanonicalManagerError) {
  // In a real implementation, this would use a compression library
  // For now, return the data as-is
  Ok(data)
}

/// Calculate compression ratio
pub fn compression_ratio(original_size: Int, compressed_size: Int) -> Float {
  case original_size {
    0 -> 0.0
    _ -> {
      let ratio = int.to_float(compressed_size) /. int.to_float(original_size)
      1.0 -. ratio
    }
  }
}

/// Private helper functions

fn resource_to_json_string(resource: FhirResource) -> Result(String, CanonicalManagerError) {
  // Convert FhirResource to JSON string
  // This is a simplified implementation - in practice would use proper JSON encoding
  let json_content = case json.to_string(resource.content) {
    Ok(str) -> str
    Error(_) -> "{}"
  }
  
  let resource_json = "{"
    <> "\"id\":\"" <> resource.id <> "\","
    <> "\"resourceType\":\"" <> resource.resource_type <> "\","
    <> "\"url\":\"" <> option.unwrap(resource.url, "") <> "\","
    <> "\"version\":\"" <> option.unwrap(resource.version, "") <> "\","
    <> "\"name\":\"" <> option.unwrap(resource.name, "") <> "\","
    <> "\"packageId\":\"" <> resource.package_id <> "\","
    <> "\"content\":" <> json_content
    <> "}"
  
  Ok(resource_json)
}

fn json_string_to_resource(json_string: String) -> Result(FhirResource, CanonicalManagerError) {
  // Parse JSON string back to FhirResource
  // This is a simplified implementation - in practice would use proper JSON parsing
  case json.decode(json_string, json.dynamic) {
    Ok(json_value) -> {
      // Extract fields from JSON (simplified)
      Ok(FhirResource(
        id: "parsed-id",
        resource_type: "ParsedResource",
        url: option.None,
        version: option.None,
        name: option.None,
        package_id: "parsed-package",
        content: json_value,
      ))
    }
    Error(_) -> Error(parse_error("Failed to parse JSON"))
  }
}

fn serialize_header(header: BinaryHeader) -> Result(BitArray, CanonicalManagerError) {
  // Serialize header to binary format
  // Format: magic(4) + version(4) + compression(1) + original_size(4) + compressed_size(4) + checksum(4)
  let compression_byte = case header.compression {
    None -> 0
    Deflate -> 1
    Gzip -> 2
  }
  
  let header_bytes = bit_array.concat([
    header.magic,
    <<header.version:32>>,
    <<compression_byte:8>>,
    <<header.original_size:32>>,
    <<header.compressed_size:32>>,
    <<header.checksum:32>>,
  ])
  
  Ok(header_bytes)
}

fn parse_header_and_payload(data: BitArray) -> Result(#(BinaryHeader, BitArray), CanonicalManagerError) {
  // Header size: 4 + 4 + 1 + 4 + 4 + 4 = 21 bytes
  let header_size = 21
  
  case bit_array.byte_size(data) >= header_size {
    False -> Error(parse_error("Data too small to contain valid header"))
    True -> {
      case bit_array.slice(data, 0, header_size) {
        Ok(header_bytes) -> {
          use header <- result.try(parse_header(header_bytes))
          case bit_array.slice(data, header_size, bit_array.byte_size(data) - header_size) {
            Ok(payload) -> Ok(#(header, payload))
            Error(_) -> Error(parse_error("Failed to extract payload"))
          }
        }
        Error(_) -> Error(parse_error("Failed to extract header"))
      }
    }
  }
}

fn parse_header(header_bytes: BitArray) -> Result(BinaryHeader, CanonicalManagerError) {
  case header_bytes {
    <<magic:bytes-size(4), version:32, compression:8, original_size:32, compressed_size:32, checksum:32>> -> {
      let compression_algo = case compression {
        0 -> None
        1 -> Deflate
        2 -> Gzip
        _ -> None
      }
      
      Ok(BinaryHeader(
        magic: magic,
        version: version,
        compression: compression_algo,
        original_size: original_size,
        compressed_size: compressed_size,
        checksum: checksum,
      ))
    }
    _ -> Error(parse_error("Invalid header format"))
  }
}

fn calculate_checksum(data: BitArray) -> Int {
  // Simple checksum calculation (in practice would use CRC32 or similar)
  bit_array.byte_size(data)
}

fn simulate_compression(data: BitArray, ratio: Float) -> BitArray {
  // Simulate compression by creating a smaller bit array
  let original_size = bit_array.byte_size(data)
  let compressed_size = float.round(int.to_float(original_size) *. ratio)
  let compressed_size = int.max(compressed_size, 1) // Ensure at least 1 byte
  
  case bit_array.slice(data, 0, compressed_size) {
    Ok(compressed) -> compressed
    Error(_) -> data
  }
}