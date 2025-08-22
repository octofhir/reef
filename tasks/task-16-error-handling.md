# Task 16: Error Handling and Edge Cases

## 🎯 Objective
Implement comprehensive error handling, edge case management, and recovery strategies.

## 📋 Requirements

### 1. Error Types and Handling
```gleam
pub type EvaluationError {
  TypeError(expected: String, actual: String, context: String)
  RuntimeError(message: String, expression: String)
  FunctionNotFound(name: String)
  PropertyNotFound(property: String, type_name: String)
  IndexOutOfBounds(index: Int, collection_size: Int)
  InvalidArgument(function: String, argument: String, message: String)
  ConversionError(from_type: String, to_type: String, value: String)
  DivisionByZero(context: String)
}

pub fn format_error(error: EvaluationError, context: EvaluationContext) -> String
pub fn create_error_trace(error: EvaluationError, expression_history: List(String)) -> String
```

### 2. Error Recovery and Propagation
```gleam
pub fn handle_empty_propagation(error: EvaluationError) -> EvaluatorResult
pub fn try_graceful_recovery(error: EvaluationError, fallback: Collection) -> EvaluatorResult
pub fn should_propagate_empty(error: EvaluationError) -> Bool
```

### 3. Edge Case Handling
```gleam
pub fn handle_null_values(collection: Collection) -> Collection
pub fn handle_empty_collections(operation: String, collections: List(Collection)) -> Option(Collection)
pub fn handle_type_mismatch(expected: String, actual: FhirValue) -> Result(FhirValue, EvaluationError)
```

### 4. Debugging and Tracing
```gleam
pub fn enable_tracing(context: EvaluationContext) -> EvaluationContext
pub fn trace_evaluation(expression: ast.Expression, result: EvaluatorResult, context: EvaluationContext) -> Nil
pub fn create_evaluation_report(expression: String, errors: List(EvaluationError)) -> String
```

## 🧪 Testing Requirements

### Error Generation Tests
```gleam
// Type errors
let type_error = evaluate_binary_op(ast.Add, [String("text")], [Integer(5)], ctx)
assert type_error == Error(TypeError("Number", "String", "addition operation"))

// Function not found
assert evaluate_function_call("nonexistent", [], ctx) == Error(FunctionNotFound("nonexistent"))

// Index out of bounds  
let index_error = get_by_index([String("a")], 5)
assert index_error == Error(IndexOutOfBounds(5, 1))
```

### Error Recovery Tests
```gleam
// Empty propagation for certain errors
let recovered = handle_empty_propagation(PropertyNotFound("missing", "Patient"))
assert recovered == Ok([])

// Some errors should not recover
let fatal = handle_empty_propagation(DivisionByZero("math operation"))  
assert result.is_error(fatal)
```

### Edge Case Tests
```gleam
// Null value handling
let with_nulls = [String("test"), Null, String("value")]
let filtered = handle_null_values(with_nulls)
assert filtered == [String("test"), String("value")]

// Empty collection operations
assert handle_empty_collections("union", [[], []]) == Some([])
assert handle_empty_collections("sum", [[]]) == Some([])
```

### Debugging Support Tests
```gleam
// Tracing functionality
let traced_ctx = enable_tracing(ctx)
let result = evaluate(ast.Addition(ast.IntegerLiteral(2), ast.IntegerLiteral(3)), traced_ctx)
// Should produce trace output for debugging
```

## 📁 Files to Create
- `src/error_handling.gleam` - Error handling utilities
- `src/debugging.gleam` - Tracing and debugging support
- `test/error_handling_test.gleam` - Error handling tests
- `test/edge_cases_test.gleam` - Edge case tests

## ✅ Success Criteria
- [ ] Comprehensive error type coverage
- [ ] Appropriate error recovery strategies
- [ ] Detailed error messages with context
- [ ] Edge case handling for all operations
- [ ] Debugging and tracing capabilities
- [ ] Performance impact minimized