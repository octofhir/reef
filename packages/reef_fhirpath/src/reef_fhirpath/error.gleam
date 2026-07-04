import gleam/string

/// Comprehensive error types for FHIRPath evaluation
pub type EvaluationError {
  TypeError(message: String, context: String)
  RuntimeError(message: String, context: String)
  UnknownFunction(name: String)
  UnknownVariable(name: String)
  InvalidArguments(function: String, expected: Int, actual: Int)
  PathNavigationError(path: String, message: String)
  ConversionError(from_type: String, to_type: String, value: String)
  IndexOutOfBounds(index: Int, collection_size: Int)
  DivisionByZero(context: String)
  EmptyCollection(operation: String)
}

/// Format an evaluation error with context information
pub fn format_error(
  error: EvaluationError,
  call_stack: List(String),
) -> String {
  let base_message = case error {
    TypeError(message, context) ->
      "Type Error: " <> message <> " (in " <> context <> ")"

    RuntimeError(message, context) ->
      "Runtime Error: " <> message <> " (in " <> context <> ")"

    UnknownFunction(name) ->
      "Unknown Function: '" <> name <> "' is not a valid function"

    UnknownVariable(name) ->
      "Unknown Variable: '$" <> name <> "' is not defined in this context"

    InvalidArguments(function, expected, actual) ->
      "Invalid Arguments: Function '"
      <> function
      <> "' expects "
      <> string.inspect(expected)
      <> " arguments but got "
      <> string.inspect(actual)

    PathNavigationError(path, message) ->
      "Path Navigation Error: Cannot navigate '" <> path <> "' - " <> message

    ConversionError(from_type, to_type, value) ->
      "Conversion Error: Cannot convert '"
      <> value
      <> "' from "
      <> from_type
      <> " to "
      <> to_type

    IndexOutOfBounds(index, size) ->
      "Index Out of Bounds: Index "
      <> string.inspect(index)
      <> " is out of bounds for collection of size "
      <> string.inspect(size)

    DivisionByZero(context) -> "Division by Zero: " <> context

    EmptyCollection(operation) ->
      "Empty Collection: Cannot perform '"
      <> operation
      <> "' on empty collection"
  }

  case call_stack {
    [] -> base_message
    stack -> {
      let stack_trace = "Call Stack:\n  " <> string.join(stack, "\n  ")
      base_message <> "\n\n" <> stack_trace
    }
  }
}

/// Create a type error with context
pub fn type_error(message: String, context: String) -> EvaluationError {
  TypeError(message, context)
}

/// Create a runtime error with context
pub fn runtime_error(message: String, context: String) -> EvaluationError {
  RuntimeError(message, context)
}

/// Create an unknown function error
pub fn unknown_function(name: String) -> EvaluationError {
  UnknownFunction(name)
}

/// Create an unknown variable error
pub fn unknown_variable(name: String) -> EvaluationError {
  UnknownVariable(name)
}

/// Create an invalid arguments error
pub fn invalid_arguments(
  function: String,
  expected: Int,
  actual: Int,
) -> EvaluationError {
  InvalidArguments(function, expected, actual)
}

/// Create a path navigation error
pub fn path_navigation_error(path: String, message: String) -> EvaluationError {
  PathNavigationError(path, message)
}

/// Create a conversion error
pub fn conversion_error(
  from_type: String,
  to_type: String,
  value: String,
) -> EvaluationError {
  ConversionError(from_type, to_type, value)
}

/// Create an index out of bounds error
pub fn index_out_of_bounds(
  index: Int,
  collection_size: Int,
) -> EvaluationError {
  IndexOutOfBounds(index, collection_size)
}

/// Create a division by zero error
pub fn division_by_zero(context: String) -> EvaluationError {
  DivisionByZero(context)
}

/// Create an empty collection error
pub fn empty_collection(operation: String) -> EvaluationError {
  EmptyCollection(operation)
}

/// Check if an error is recoverable (should return empty instead of failing)
pub fn is_recoverable(error: EvaluationError) -> Bool {
  case error {
    PathNavigationError(_, _) -> True
    UnknownVariable(_) -> True
    IndexOutOfBounds(_, _) -> True
    EmptyCollection(_) -> True
    _ -> False
  }
}
