import gleam/string
import gleeunit
import gleeunit/should
import reef_fhirpath/error

pub fn main() {
  gleeunit.main()
}

// Error creation tests

pub fn type_error_test() {
  let err = error.type_error("Expected number", "addition")
  case err {
    error.TypeError("Expected number", "addition") -> True
    _ -> False
  }
  |> should.be_true
}

pub fn runtime_error_test() {
  let err = error.runtime_error("Null reference", "property access")
  case err {
    error.RuntimeError("Null reference", "property access") -> True
    _ -> False
  }
  |> should.be_true
}

pub fn unknown_function_test() {
  let err = error.unknown_function("invalidFunc")
  case err {
    error.UnknownFunction("invalidFunc") -> True
    _ -> False
  }
  |> should.be_true
}

pub fn unknown_variable_test() {
  let err = error.unknown_variable("undefinedVar")
  case err {
    error.UnknownVariable("undefinedVar") -> True
    _ -> False
  }
  |> should.be_true
}

pub fn invalid_arguments_test() {
  let err = error.invalid_arguments("substring", 2, 3)
  case err {
    error.InvalidArguments("substring", 2, 3) -> True
    _ -> False
  }
  |> should.be_true
}

pub fn path_navigation_error_test() {
  let err = error.path_navigation_error("Patient.invalid", "Property not found")
  case err {
    error.PathNavigationError("Patient.invalid", "Property not found") -> True
    _ -> False
  }
  |> should.be_true
}

pub fn conversion_error_test() {
  let err = error.conversion_error("String", "Integer", "abc")
  case err {
    error.ConversionError("String", "Integer", "abc") -> True
    _ -> False
  }
  |> should.be_true
}

pub fn index_out_of_bounds_test() {
  let err = error.index_out_of_bounds(5, 3)
  case err {
    error.IndexOutOfBounds(5, 3) -> True
    _ -> False
  }
  |> should.be_true
}

pub fn division_by_zero_test() {
  let err = error.division_by_zero("arithmetic operation")
  case err {
    error.DivisionByZero("arithmetic operation") -> True
    _ -> False
  }
  |> should.be_true
}

pub fn empty_collection_test() {
  let err = error.empty_collection("first()")
  case err {
    error.EmptyCollection("first()") -> True
    _ -> False
  }
  |> should.be_true
}

// Error formatting tests

pub fn format_error_no_stack_test() {
  let err = error.type_error("Expected Boolean", "logical operation")
  let formatted = error.format_error(err, [])

  formatted
  |> should.equal("Type Error: Expected Boolean (in logical operation)")
}

pub fn format_error_with_stack_test() {
  let err = error.unknown_function("invalidFunc")
  let call_stack = ["where", "Patient.select"]
  let formatted = error.format_error(err, call_stack)

  formatted
  |> string.contains("Unknown Function: 'invalidFunc' is not a valid function")
  |> should.be_true

  formatted
  |> string.contains("Call Stack:")
  |> should.be_true

  formatted
  |> string.contains("where")
  |> should.be_true

  formatted
  |> string.contains("Patient.select")
  |> should.be_true
}

pub fn format_runtime_error_test() {
  let err = error.runtime_error("Null pointer", "property access")
  let formatted = error.format_error(err, [])

  formatted
  |> should.equal("Runtime Error: Null pointer (in property access)")
}

pub fn format_unknown_variable_test() {
  let err = error.unknown_variable("missingVar")
  let formatted = error.format_error(err, [])

  formatted
  |> should.equal(
    "Unknown Variable: '$missingVar' is not defined in this context",
  )
}

pub fn format_invalid_arguments_test() {
  let err = error.invalid_arguments("contains", 2, 1)
  let formatted = error.format_error(err, [])

  formatted
  |> string.contains("Function 'contains' expects 2 arguments but got 1")
  |> should.be_true
}

pub fn format_path_navigation_error_test() {
  let err = error.path_navigation_error("Patient.badPath", "No such property")
  let formatted = error.format_error(err, [])

  formatted
  |> should.equal(
    "Path Navigation Error: Cannot navigate 'Patient.badPath' - No such property",
  )
}

pub fn format_conversion_error_test() {
  let err = error.conversion_error("String", "Integer", "hello")
  let formatted = error.format_error(err, [])

  formatted
  |> should.equal(
    "Conversion Error: Cannot convert 'hello' from String to Integer",
  )
}

pub fn format_index_out_of_bounds_test() {
  let err = error.index_out_of_bounds(10, 5)
  let formatted = error.format_error(err, [])

  formatted
  |> string.contains("Index 10 is out of bounds for collection of size 5")
  |> should.be_true
}

pub fn format_division_by_zero_test() {
  let err = error.division_by_zero("mathematical operation")
  let formatted = error.format_error(err, [])

  formatted
  |> should.equal("Division by Zero: mathematical operation")
}

pub fn format_empty_collection_test() {
  let err = error.empty_collection("last()")
  let formatted = error.format_error(err, [])

  formatted
  |> should.equal(
    "Empty Collection: Cannot perform 'last()' on empty collection",
  )
}

// Error recoverability tests

pub fn is_recoverable_test() {
  // Recoverable errors
  error.path_navigation_error("invalid.path", "not found")
  |> error.is_recoverable
  |> should.be_true

  error.unknown_variable("missing")
  |> error.is_recoverable
  |> should.be_true

  error.index_out_of_bounds(5, 3)
  |> error.is_recoverable
  |> should.be_true

  error.empty_collection("first()")
  |> error.is_recoverable
  |> should.be_true

  // Non-recoverable errors
  error.type_error("mismatch", "context")
  |> error.is_recoverable
  |> should.be_false

  error.division_by_zero("math")
  |> error.is_recoverable
  |> should.be_false

  error.unknown_function("bad")
  |> error.is_recoverable
  |> should.be_false
}
