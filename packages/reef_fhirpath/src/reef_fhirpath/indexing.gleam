/// Index operations and array access
/// 
/// This module handles index-based access to collections, slicing operations,
/// and advanced indexing patterns for FHIRPath expressions.
import gleam/int
import gleam/list
import gleam/option.{type Option}
import reef_fhirpath/ast
import reef_fhirpath/context.{type EvaluationContext}
import reef_fhirpath/error.{type EvaluationError}
import reef_fhirpath/value.{type Collection, type FhirValue}

/// Apply an index expression to a collection
pub fn apply_index(
  collection: Collection,
  index_expr: ast.Expression,
  _context: EvaluationContext,
) -> Result(Collection, EvaluationError) {
  // This would typically evaluate the index expression in the given context
  // For now, handle simple integer indices
  case index_expr {
    ast.IntegerLiteral(index) -> get_by_index(collection, index)
    _ ->
      Error(error.type_error(
        "Complex index expressions not yet supported",
        "index operation",
      ))
  }
}

/// Get an item by integer index
pub fn get_by_index(
  collection: Collection,
  index: Int,
) -> Result(Collection, EvaluationError) {
  case index >= 0 {
    True -> {
      case list.drop(collection, index) {
        [item, ..] -> Ok([item])
        [] -> Ok([])
        // Index out of bounds returns empty
      }
    }
    False -> {
      // Negative indices count from the end
      let length = list.length(collection)
      let positive_index = length + index
      case positive_index >= 0 {
        True -> get_by_index(collection, positive_index)
        False -> Ok([])
        // Still out of bounds
      }
    }
  }
}

/// Slice a collection from start to end (exclusive)
pub fn slice_collection(
  collection: Collection,
  start: Int,
  end: Option(Int),
) -> Collection {
  let length = list.length(collection)
  let safe_start = int.max(0, start)

  case end {
    option.Some(end_index) -> {
      let safe_end = int.min(length, end_index)
      case safe_end > safe_start {
        True -> {
          collection
          |> list.drop(safe_start)
          |> list.take(safe_end - safe_start)
        }
        False -> []
      }
    }
    option.None -> list.drop(collection, safe_start)
  }
}

/// Get the first item in a collection
pub fn get_first(
  collection: Collection,
) -> Result(Collection, EvaluationError) {
  case collection {
    [first, ..] -> Ok([first])
    [] -> Ok([])
  }
}

/// Get the last item in a collection
pub fn get_last(collection: Collection) -> Result(Collection, EvaluationError) {
  case list.reverse(collection) {
    [last, ..] -> Ok([last])
    [] -> Ok([])
  }
}

/// Get the tail of a collection (all but first)
pub fn get_tail(collection: Collection) -> Collection {
  case collection {
    [_, ..tail] -> tail
    [] -> []
  }
}

/// Take the first N items from a collection
pub fn take_first(collection: Collection, count: Int) -> Collection {
  case count > 0 {
    True -> list.take(collection, count)
    False -> []
  }
}

/// Skip the first N items from a collection
pub fn skip_first(collection: Collection, count: Int) -> Collection {
  case count > 0 {
    True -> list.drop(collection, count)
    False -> collection
  }
}

/// Check if an index is valid for a collection
pub fn is_valid_index(collection: Collection, index: Int) -> Bool {
  let length = list.length(collection)
  case index >= 0 {
    True -> index < length
    False -> {
      let positive_index = length + index
      positive_index >= 0 && positive_index < length
    }
  }
}

/// Get all valid indices for a collection
pub fn get_valid_indices(collection: Collection) -> List(Int) {
  let length = list.length(collection)
  case length {
    0 -> []
    _ -> list.index_map(collection, fn(_, i) { i })
  }
}

/// Index with bounds checking and error reporting
pub fn safe_index(
  collection: Collection,
  index: Int,
) -> Result(FhirValue, EvaluationError) {
  case is_valid_index(collection, index) {
    True -> {
      case get_by_index(collection, index) {
        Ok([item]) -> Ok(item)
        Ok([]) ->
          Error(error.index_out_of_bounds(index, list.length(collection)))
        Ok(_) ->
          Error(error.runtime_error(
            "Unexpected multiple items from index",
            "index operation",
          ))
        Error(e) -> Error(e)
      }
    }
    False -> Error(error.index_out_of_bounds(index, list.length(collection)))
  }
}

/// Multi-dimensional indexing for nested arrays
pub fn multi_index(
  collection: Collection,
  indices: List(Int),
) -> Result(Collection, EvaluationError) {
  case indices {
    [] -> Ok(collection)
    [first_index, ..rest_indices] -> {
      case get_by_index(collection, first_index) {
        Ok([item]) -> {
          case rest_indices {
            [] -> Ok([item])
            _ -> {
              case item {
                value.Array(nested_items) ->
                  multi_index(nested_items, rest_indices)
                _ ->
                  Error(error.type_error(
                    "Cannot index into non-array value",
                    "multi-index",
                  ))
              }
            }
          }
        }
        Ok([]) -> Ok([])
        Ok(_) ->
          Error(error.runtime_error(
            "Unexpected multiple items from index",
            "multi-index",
          ))
        Error(e) -> Error(e)
      }
    }
  }
}

/// Range-based indexing (e.g., [1..3])
pub fn range_index(
  collection: Collection,
  start: Int,
  end: Int,
) -> Result(Collection, EvaluationError) {
  case start <= end {
    True -> Ok(slice_collection(collection, start, option.Some(end + 1)))
    False ->
      Error(error.runtime_error(
        "Invalid range: start must be <= end",
        "range index",
      ))
  }
}

/// Conditional indexing based on a predicate
pub fn conditional_index(
  collection: Collection,
  predicate: fn(FhirValue) -> Bool,
) -> Collection {
  list.filter(collection, predicate)
}

/// Find index of first matching item
pub fn find_index(
  collection: Collection,
  predicate: fn(FhirValue) -> Bool,
) -> Option(Int) {
  find_index_helper(collection, predicate, 0)
}

fn find_index_helper(
  collection: Collection,
  predicate: fn(FhirValue) -> Bool,
  current_index: Int,
) -> Option(Int) {
  case collection {
    [] -> option.None
    [first, ..rest] -> {
      case predicate(first) {
        True -> option.Some(current_index)
        False -> find_index_helper(rest, predicate, current_index + 1)
      }
    }
  }
}

/// Find all indices of matching items
pub fn find_all_indices(
  collection: Collection,
  predicate: fn(FhirValue) -> Bool,
) -> List(Int) {
  find_all_indices_helper(collection, predicate, 0, [])
}

fn find_all_indices_helper(
  collection: Collection,
  predicate: fn(FhirValue) -> Bool,
  current_index: Int,
  acc: List(Int),
) -> List(Int) {
  case collection {
    [] -> list.reverse(acc)
    [first, ..rest] -> {
      let new_acc = case predicate(first) {
        True -> [current_index, ..acc]
        False -> acc
      }
      find_all_indices_helper(rest, predicate, current_index + 1, new_acc)
    }
  }
}

/// Group consecutive items by index ranges
pub fn group_by_ranges(
  collection: Collection,
  range_size: Int,
) -> List(Collection) {
  case range_size > 0 {
    True -> group_by_ranges_helper(collection, range_size, [])
    False -> []
  }
}

fn group_by_ranges_helper(
  collection: Collection,
  range_size: Int,
  acc: List(Collection),
) -> List(Collection) {
  case collection {
    [] -> list.reverse(acc)
    _ -> {
      let chunk = list.take(collection, range_size)
      let remaining = list.drop(collection, range_size)
      group_by_ranges_helper(remaining, range_size, [chunk, ..acc])
    }
  }
}

/// Interleave collections (zip-like operation with indexing)
pub fn interleave_indexed(collections: List(Collection)) -> Collection {
  interleave_helper(collections, 0, [])
}

fn interleave_helper(
  collections: List(Collection),
  index: Int,
  acc: Collection,
) -> Collection {
  let items_at_index =
    list.fold(collections, [], fn(acc, collection) {
      case get_by_index(collection, index) {
        Ok([item]) -> [item, ..acc]
        _ -> acc
      }
    })
    |> list.reverse

  case items_at_index {
    [] -> list.reverse(acc)
    _ -> {
      let new_acc = list.append(list.reverse(items_at_index), acc)
      interleave_helper(collections, index + 1, new_acc)
    }
  }
}

/// Rotate collection elements by N positions
pub fn rotate(collection: Collection, positions: Int) -> Collection {
  let length = list.length(collection)
  case length {
    0 -> []
    _ -> {
      let normalized_positions = positions % length
      let positive_positions = case normalized_positions < 0 {
        True -> length + normalized_positions
        False -> normalized_positions
      }
      let split_point = length - positive_positions
      let tail = list.drop(collection, split_point)
      let head = list.take(collection, split_point)
      list.append(tail, head)
    }
  }
}

/// Reverse the order of items in a collection
pub fn reverse_collection(collection: Collection) -> Collection {
  list.reverse(collection)
}

/// Check if collection is empty
pub fn is_empty(collection: Collection) -> Bool {
  case collection {
    [] -> True
    _ -> False
  }
}

/// Get the length of a collection
pub fn collection_length(collection: Collection) -> Int {
  list.length(collection)
}

/// Index-based operations with FHIRPath semantics
pub fn fhirpath_index(collection: Collection, index: Int) -> Collection {
  // FHIRPath uses 0-based indexing but out-of-bounds returns empty
  case get_by_index(collection, index) {
    Ok(result) -> result
    Error(_) -> []
  }
}
