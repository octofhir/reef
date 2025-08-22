# Task 02: Storage and Caching System

## 🎯 Objective
Implement the storage layer with binary format, compression, and LRU caching for optimal performance.

## 📋 Requirements

### 1. Storage Interface
```gleam
pub type StorageManager {
  StorageManager(
    cache_dir: String,
    max_size: Int,
    compression_enabled: Bool,
    lru_cache: LruCache(String, FhirResource),
  )
}

pub type StorageEntry {
  StorageEntry(
    key: String,
    data: BitArray,
    compressed: Bool,
    created_at: Int,
    accessed_at: Int,
    size_bytes: Int,
  )
}

pub fn new_storage_manager(config: StorageConfig) -> Result(StorageManager, StorageError)
pub fn store_resource(manager: StorageManager, key: String, resource: FhirResource) -> Result(Nil, StorageError)
pub fn retrieve_resource(manager: StorageManager, key: String) -> Result(Option(FhirResource), StorageError)
pub fn delete_resource(manager: StorageManager, key: String) -> Result(Nil, StorageError)
pub fn clear_cache(manager: StorageManager) -> Result(Nil, StorageError)
```

### 2. Binary Serialization
```gleam
pub fn serialize_resource(resource: FhirResource) -> Result(BitArray, SerializationError)
pub fn deserialize_resource(data: BitArray) -> Result(FhirResource, SerializationError)
pub fn compress_data(data: BitArray) -> Result(BitArray, CompressionError)
pub fn decompress_data(data: BitArray) -> Result(BitArray, CompressionError)
```

### 3. LRU Cache Implementation
```gleam
pub type LruCache(k, v) {
  LruCache(
    capacity: Int,
    size: Int,
    items: Dict(k, CacheNode(k, v)),
    head: Option(CacheNode(k, v)),
    tail: Option(CacheNode(k, v)),
  )
}

pub type CacheNode(k, v) {
  CacheNode(
    key: k,
    value: v,
    prev: Option(CacheNode(k, v)),
    next: Option(CacheNode(k, v)),
  )
}

pub fn new_lru_cache(capacity: Int) -> LruCache(k, v)
pub fn lru_get(cache: LruCache(k, v), key: k) -> #(Option(v), LruCache(k, v))
pub fn lru_put(cache: LruCache(k, v), key: k, value: v) -> LruCache(k, v)
pub fn lru_remove(cache: LruCache(k, v), key: k) -> LruCache(k, v)
```

### 4. Disk Storage Operations
```gleam
pub fn ensure_cache_directory(path: String) -> Result(Nil, IoError)
pub fn write_to_disk(path: String, data: BitArray) -> Result(Nil, IoError)
pub fn read_from_disk(path: String) -> Result(BitArray, IoError)
pub fn delete_from_disk(path: String) -> Result(Nil, IoError)
pub fn list_cache_files(cache_dir: String) -> Result(List(String), IoError)
```

### 5. Cache Management
```gleam
pub fn cache_size_bytes(manager: StorageManager) -> Int
pub fn cache_entry_count(manager: StorageManager) -> Int
pub fn evict_least_recently_used(manager: StorageManager) -> Result(Nil, StorageError)
pub fn cleanup_expired_entries(manager: StorageManager, max_age_hours: Int) -> Result(Int, StorageError)
pub fn get_cache_statistics(manager: StorageManager) -> CacheStatistics
```

## 🧪 Testing Requirements

### Storage Operations Tests
```gleam
pub fn store_retrieve_resource_test() {
  let manager = new_test_storage_manager()
  let resource = create_test_resource()
  
  store_resource(manager, "test-key", resource)
  |> should.be_ok
  
  retrieve_resource(manager, "test-key")
  |> should.be_ok
  |> should.equal(option.Some(resource))
}

pub fn cache_eviction_test() {
  let small_cache = new_storage_manager_with_capacity(2)
  
  // Fill cache beyond capacity
  store_resource(small_cache, "key1", resource1) |> should.be_ok
  store_resource(small_cache, "key2", resource2) |> should.be_ok
  store_resource(small_cache, "key3", resource3) |> should.be_ok
  
  // First item should be evicted
  retrieve_resource(small_cache, "key1")
  |> should.be_ok
  |> should.equal(option.None)
}
```

### Compression Tests
```gleam
pub fn compression_test() {
  let original_data = generate_large_test_data()
  let compressed = compress_data(original_data) |> should.be_ok
  
  // Compressed should be smaller
  bit_array.byte_size(compressed) |> should.be_less_than(bit_array.byte_size(original_data))
  
  // Decompression should restore original
  decompress_data(compressed)
  |> should.be_ok
  |> should.equal(original_data)
}
```

### LRU Cache Tests
```gleam
pub fn lru_cache_basic_operations_test() {
  let cache = new_lru_cache(3)
  
  let cache = lru_put(cache, "a", 1)
  let cache = lru_put(cache, "b", 2)
  let cache = lru_put(cache, "c", 3)
  
  let #(value, cache) = lru_get(cache, "a")
  value |> should.equal(option.Some(1))
}
```

## 📁 Files to Create
- `src/storage.gleam` - Main storage manager
- `src/binary.gleam` - Binary serialization/compression
- `src/lru_cache.gleam` - LRU cache implementation
- `src/disk_io.gleam` - Disk I/O operations
- `test/storage_test.gleam` - Storage operation tests
- `test/lru_cache_test.gleam` - LRU cache tests
- `test/compression_test.gleam` - Compression tests

## 🔗 Dependencies
- `gleam/bit_array` for binary data handling
- `gleam/dict` for in-memory storage
- Platform-specific file I/O libraries
- Compression library (implementation dependent)

## ✅ Success Criteria
- [ ] Efficient binary storage with compression
- [ ] Working LRU cache with proper eviction
- [ ] Disk persistence for cached resources
- [ ] Cache size management and cleanup
- [ ] Performance optimized for frequent access
- [ ] Memory usage stays within configured limits

## 📊 Performance Goals
- LRU cache operations in O(1) time
- Compression ratio > 60% for typical FHIR resources
- Cache lookup under 1ms for memory-cached items
- Disk I/O minimized through efficient caching
- Memory usage within 70% of configured maximum