import gleeunit
import gleeunit/should
import gleam/option
import value
import indexing

pub fn main() {
  gleeunit.main()
}

// Basic indexing tests
pub fn get_by_index_test() {
  let collection = [
    value.String("first"),
    value.String("second"),
    value.String("third")
  ]
  
  // Test positive indices
  indexing.get_by_index(collection, 0)
  |> should.be_ok
  |> should.equal([value.String("first")])
  
  indexing.get_by_index(collection, 1)
  |> should.be_ok
  |> should.equal([value.String("second")])
  
  indexing.get_by_index(collection, 2)
  |> should.be_ok
  |> should.equal([value.String("third")])
  
  // Test out of bounds returns empty
  indexing.get_by_index(collection, 5)
  |> should.be_ok
  |> should.equal([])
}

pub fn negative_index_test() {
  let collection = [
    value.String("first"),
    value.String("second"),
    value.String("third")
  ]
  
  // Test negative indices (from end)
  indexing.get_by_index(collection, -1)
  |> should.be_ok
  |> should.equal([value.String("third")])
  
  indexing.get_by_index(collection, -2)
  |> should.be_ok
  |> should.equal([value.String("second")])
  
  indexing.get_by_index(collection, -3)
  |> should.be_ok
  |> should.equal([value.String("first")])
  
  // Test negative out of bounds
  indexing.get_by_index(collection, -5)
  |> should.be_ok
  |> should.equal([])
}

pub fn slice_collection_test() {
  let collection = [
    value.String("a"),
    value.String("b"),
    value.String("c"),
    value.String("d"),
    value.String("e")
  ]
  
  // Test basic slicing
  indexing.slice_collection(collection, 1, option.Some(3))
  |> should.equal([value.String("b"), value.String("c")])
  
  // Test slice from start
  indexing.slice_collection(collection, 0, option.Some(2))
  |> should.equal([value.String("a"), value.String("b")])
  
  // Test slice to end
  indexing.slice_collection(collection, 3, option.None)
  |> should.equal([value.String("d"), value.String("e")])
  
  // Test empty slice
  indexing.slice_collection(collection, 5, option.Some(10))
  |> should.equal([])
}

pub fn first_last_test() {
  let collection = [
    value.String("first"),
    value.String("middle"),
    value.String("last")
  ]
  
  // Test get first
  indexing.get_first(collection)
  |> should.be_ok
  |> should.equal([value.String("first")])
  
  // Test get last
  indexing.get_last(collection)
  |> should.be_ok
  |> should.equal([value.String("last")])
  
  // Test empty collection
  indexing.get_first([])
  |> should.be_ok
  |> should.equal([])
  
  indexing.get_last([])
  |> should.be_ok
  |> should.equal([])
}

pub fn tail_test() {
  let collection = [
    value.String("first"),
    value.String("second"),
    value.String("third")
  ]
  
  // Test tail (all but first)
  indexing.get_tail(collection)
  |> should.equal([value.String("second"), value.String("third")])
  
  // Test tail of single item
  indexing.get_tail([value.String("only")])
  |> should.equal([])
  
  // Test tail of empty collection
  indexing.get_tail([])
  |> should.equal([])
}

pub fn take_skip_test() {
  let collection = [
    value.String("a"),
    value.String("b"),
    value.String("c"),
    value.String("d")
  ]
  
  // Test take first N
  indexing.take_first(collection, 2)
  |> should.equal([value.String("a"), value.String("b")])
  
  // Test skip first N
  indexing.skip_first(collection, 2)
  |> should.equal([value.String("c"), value.String("d")])
  
  // Test take more than available
  indexing.take_first(collection, 10)
  |> should.equal(collection)
  
  // Test skip more than available
  indexing.skip_first(collection, 10)
  |> should.equal([])
}

pub fn index_validation_test() {
  let collection = [
    value.String("a"),
    value.String("b"),
    value.String("c")
  ]
  
  // Test valid indices
  indexing.is_valid_index(collection, 0)
  |> should.be_true
  
  indexing.is_valid_index(collection, 2)
  |> should.be_true
  
  indexing.is_valid_index(collection, -1)
  |> should.be_true
  
  // Test invalid indices
  indexing.is_valid_index(collection, 3)
  |> should.be_false
  
  indexing.is_valid_index(collection, -4)
  |> should.be_false
  
  // Test get valid indices
  indexing.get_valid_indices(collection)
  |> should.equal([0, 1, 2])
}

pub fn safe_index_test() {
  let collection = [
    value.String("a"),
    value.String("b"),
    value.String("c")
  ]
  
  // Test safe indexing within bounds
  indexing.safe_index(collection, 1)
  |> should.be_ok
  |> should.equal(value.String("b"))
  
  // Test safe indexing out of bounds
  indexing.safe_index(collection, 5)
  |> should.be_error
}

pub fn range_index_test() {
  let collection = [
    value.String("a"),
    value.String("b"),
    value.String("c"),
    value.String("d"),
    value.String("e")
  ]
  
  // Test valid range
  indexing.range_index(collection, 1, 3)
  |> should.be_ok
  |> should.equal([value.String("b"), value.String("c"), value.String("d")])
  
  // Test invalid range (start > end)
  indexing.range_index(collection, 3, 1)
  |> should.be_error
}

pub fn find_index_test() {
  let collection = [
    value.String("apple"),
    value.String("banana"),
    value.String("cherry")
  ]
  
  // Test finding existing item
  indexing.find_index(collection, fn(item) {
    case item {
      value.String("banana") -> True
      _ -> False
    }
  })
  |> should.equal(option.Some(1))
  
  // Test finding non-existing item
  indexing.find_index(collection, fn(item) {
    case item {
      value.String("grape") -> True
      _ -> False
    }
  })
  |> should.equal(option.None)
}

pub fn find_all_indices_test() {
  let collection = [
    value.String("apple"),
    value.String("banana"),
    value.String("apple"),
    value.String("cherry")
  ]
  
  // Test finding all matching indices
  indexing.find_all_indices(collection, fn(item) {
    case item {
      value.String("apple") -> True
      _ -> False
    }
  })
  |> should.equal([0, 2])
}

pub fn group_by_ranges_test() {
  let collection = [
    value.String("a"),
    value.String("b"),
    value.String("c"),
    value.String("d"),
    value.String("e")
  ]
  
  // Test grouping by ranges
  indexing.group_by_ranges(collection, 2)
  |> should.equal([
    [value.String("a"), value.String("b")],
    [value.String("c"), value.String("d")],
    [value.String("e")]
  ])
  
  // Test invalid range size
  indexing.group_by_ranges(collection, 0)
  |> should.equal([])
}

pub fn rotate_test() {
  let collection = [
    value.String("a"),
    value.String("b"),
    value.String("c"),
    value.String("d")
  ]
  
  // Test rotate right
  indexing.rotate(collection, 1)
  |> should.equal([
    value.String("d"),
    value.String("a"),
    value.String("b"),
    value.String("c")
  ])
  
  // Test rotate left
  indexing.rotate(collection, -1)
  |> should.equal([
    value.String("b"),
    value.String("c"),
    value.String("d"),
    value.String("a")
  ])
}

pub fn reverse_test() {
  let collection = [
    value.String("first"),
    value.String("second"),
    value.String("third")
  ]
  
  indexing.reverse_collection(collection)
  |> should.equal([
    value.String("third"),
    value.String("second"),
    value.String("first")
  ])
}

pub fn collection_properties_test() {
  let collection = [value.String("a"), value.String("b")]
  let empty_collection = []
  
  // Test length
  indexing.collection_length(collection)
  |> should.equal(2)
  
  indexing.collection_length(empty_collection)
  |> should.equal(0)
  
  // Test empty check
  indexing.is_empty(collection)
  |> should.be_false
  
  indexing.is_empty(empty_collection)
  |> should.be_true
}

pub fn fhirpath_index_test() {
  let collection = [
    value.String("a"),
    value.String("b"),
    value.String("c")
  ]
  
  // Test FHIRPath semantics (out of bounds returns empty, not error)
  indexing.fhirpath_index(collection, 1)
  |> should.equal([value.String("b")])
  
  indexing.fhirpath_index(collection, 5)
  |> should.equal([])
}