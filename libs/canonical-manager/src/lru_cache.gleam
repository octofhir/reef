/// LRU (Least Recently Used) cache implementation
/// 
/// This module provides an efficient O(1) LRU cache implementation using
/// a combination of a hash map and doubly-linked list.

import gleam/dict.{type Dict}
import gleam/option.{type Option}

/// LRU cache with configurable capacity
pub type LruCache(k, v) {
  LruCache(
    capacity: Int,
    size: Int,
    items: Dict(k, CacheNode(k, v)),
    head: Option(CacheNode(k, v)),
    tail: Option(CacheNode(k, v)),
  )
}

/// Node in the doubly-linked list
pub type CacheNode(k, v) {
  CacheNode(
    key: k,
    value: v,
    prev: Option(CacheNode(k, v)),
    next: Option(CacheNode(k, v)),
  )
}

/// Create a new LRU cache with the specified capacity
pub fn new(capacity: Int) -> LruCache(k, v) {
  LruCache(
    capacity: capacity,
    size: 0,
    items: dict.new(),
    head: option.None,
    tail: option.None,
  )
}

/// Get a value from the cache, moving it to the front (most recently used)
pub fn get(cache: LruCache(k, v), key: k) -> #(Option(v), LruCache(k, v)) {
  case dict.get(cache.items, key) {
    Ok(node) -> {
      let updated_cache = move_to_front(cache, node)
      #(option.Some(node.value), updated_cache)
    }
    Error(_) -> #(option.None, cache)
  }
}

/// Put a key-value pair into the cache
pub fn put(cache: LruCache(k, v), key: k, value: v) -> LruCache(k, v) {
  case dict.get(cache.items, key) {
    Ok(existing_node) -> {
      // Update existing node
      let updated_node = CacheNode(..existing_node, value: value)
      let updated_items = dict.insert(cache.items, key, updated_node)
      let updated_cache = LruCache(..cache, items: updated_items)
      move_to_front(updated_cache, updated_node)
    }
    Error(_) -> {
      // Add new node
      let new_node = CacheNode(
        key: key,
        value: value,
        prev: option.None,
        next: option.None,
      )
      add_new_node(cache, new_node)
    }
  }
}

/// Remove a key from the cache
pub fn remove(cache: LruCache(k, v), key: k) -> LruCache(k, v) {
  case dict.get(cache.items, key) {
    Ok(node) -> remove_node(cache, node)
    Error(_) -> cache
  }
}

/// Get the current size of the cache
pub fn size(cache: LruCache(k, v)) -> Int {
  cache.size
}

/// Get the capacity of the cache
pub fn capacity(cache: LruCache(k, v)) -> Int {
  cache.capacity
}

/// Check if the cache is empty
pub fn is_empty(cache: LruCache(k, v)) -> Bool {
  cache.size == 0
}

/// Check if the cache is full
pub fn is_full(cache: LruCache(k, v)) -> Bool {
  cache.size >= cache.capacity
}

/// Clear all items from the cache
pub fn clear(cache: LruCache(k, v)) -> LruCache(k, v) {
  LruCache(
    capacity: cache.capacity,
    size: 0,
    items: dict.new(),
    head: option.None,
    tail: option.None,
  )
}

/// Get all keys in the cache (from most to least recently used)
pub fn keys(cache: LruCache(k, v)) -> List(k) {
  keys_from_head(cache.head, [])
}

/// Get all values in the cache (from most to least recently used)
pub fn values(cache: LruCache(k, v)) -> List(v) {
  values_from_head(cache.head, [])
}

/// Private helper functions

fn add_new_node(cache: LruCache(k, v), node: CacheNode(k, v)) -> LruCache(k, v) {
  let updated_items = dict.insert(cache.items, node.key, node)
  let updated_cache = LruCache(
    ..cache,
    items: updated_items,
    size: cache.size + 1,
  )
  
  case cache.head {
    option.None -> {
      // First node
      LruCache(
        ..updated_cache,
        head: option.Some(node),
        tail: option.Some(node),
      )
    }
    option.Some(head) -> {
      // Add to front
      let updated_node = CacheNode(..node, next: option.Some(head))
      let updated_head = CacheNode(..head, prev: option.Some(updated_node))
      let updated_items = dict.insert(updated_cache.items, node.key, updated_node)
      let updated_items = dict.insert(updated_items, head.key, updated_head)
      
      let result_cache = LruCache(
        ..updated_cache,
        items: updated_items,
        head: option.Some(updated_node),
      )
      
      // Check if we need to evict
      case result_cache.size > result_cache.capacity {
        True -> evict_least_recently_used(result_cache)
        False -> result_cache
      }
    }
  }
}

fn move_to_front(cache: LruCache(k, v), node: CacheNode(k, v)) -> LruCache(k, v) {
  case cache.head {
    option.Some(head) -> {
      case node.key == head.key {
        True -> cache // Already at front
        False -> {
          // Remove from current position and add to front
          let cache_after_removal = remove_node_internal(cache, node)
          add_to_front(cache_after_removal, node)
        }
      }
    }
    option.None -> cache // Empty cache
  }
}

fn remove_node(cache: LruCache(k, v), node: CacheNode(k, v)) -> LruCache(k, v) {
  let updated_items = dict.delete(cache.items, node.key)
  let updated_cache = LruCache(
    ..cache,
    items: updated_items,
    size: cache.size - 1,
  )
  remove_node_internal(updated_cache, node)
}

fn remove_node_internal(cache: LruCache(k, v), node: CacheNode(k, v)) -> LruCache(k, v) {
  case node.prev, node.next {
    option.None, option.None -> {
      // Only node
      LruCache(..cache, head: option.None, tail: option.None)
    }
    option.None, option.Some(next) -> {
      // Head node
      let updated_next = CacheNode(..next, prev: option.None)
      let updated_items = dict.insert(cache.items, next.key, updated_next)
      LruCache(
        ..cache,
        items: updated_items,
        head: option.Some(updated_next),
      )
    }
    option.Some(prev), option.None -> {
      // Tail node
      let updated_prev = CacheNode(..prev, next: option.None)
      let updated_items = dict.insert(cache.items, prev.key, updated_prev)
      LruCache(
        ..cache,
        items: updated_items,
        tail: option.Some(updated_prev),
      )
    }
    option.Some(prev), option.Some(next) -> {
      // Middle node
      let updated_prev = CacheNode(..prev, next: option.Some(next))
      let updated_next = CacheNode(..next, prev: option.Some(prev))
      let updated_items = dict.insert(cache.items, prev.key, updated_prev)
      let updated_items = dict.insert(updated_items, next.key, updated_next)
      LruCache(..cache, items: updated_items)
    }
  }
}

fn add_to_front(cache: LruCache(k, v), node: CacheNode(k, v)) -> LruCache(k, v) {
  case cache.head {
    option.None -> {
      // Empty cache
      let clean_node = CacheNode(..node, prev: option.None, next: option.None)
      let updated_items = dict.insert(cache.items, node.key, clean_node)
      LruCache(
        ..cache,
        items: updated_items,
        head: option.Some(clean_node),
        tail: option.Some(clean_node),
      )
    }
    option.Some(head) -> {
      // Add to front
      let updated_node = CacheNode(..node, prev: option.None, next: option.Some(head))
      let updated_head = CacheNode(..head, prev: option.Some(updated_node))
      let updated_items = dict.insert(cache.items, node.key, updated_node)
      let updated_items = dict.insert(updated_items, head.key, updated_head)
      LruCache(
        ..cache,
        items: updated_items,
        head: option.Some(updated_node),
      )
    }
  }
}

fn evict_least_recently_used(cache: LruCache(k, v)) -> LruCache(k, v) {
  case cache.tail {
    option.Some(tail) -> remove_node(cache, tail)
    option.None -> cache
  }
}

fn keys_from_head(node: Option(CacheNode(k, v)), acc: List(k)) -> List(k) {
  case node {
    option.None -> acc
    option.Some(current) -> {
      keys_from_head(current.next, [current.key, ..acc])
    }
  }
}

fn values_from_head(node: Option(CacheNode(k, v)), acc: List(v)) -> List(v) {
  case node {
    option.None -> acc
    option.Some(current) -> {
      values_from_head(current.next, [current.value, ..acc])
    }
  }
}