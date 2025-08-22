# Task 14: Function Calls and Method Chaining

## 🎯 Objective
Implement function call evaluation and method chaining with proper argument handling and context management.

## 📋 Requirements

### 1. Function Call Evaluation
```gleam
pub fn evaluate_function_call(name: String, args: List(ast.Expression), context: EvaluationContext) -> EvaluatorResult
pub fn resolve_function(name: String, context: EvaluationContext) -> Result(Function, EvaluationError)
pub fn validate_argument_count(name: String, expected: Int, actual: Int) -> Result(Nil, EvaluationError)
pub fn evaluate_arguments(args: List(ast.Expression), context: EvaluationContext) -> Result(List(Collection), EvaluationError)
```

### 2. Method Chaining Support
```gleam
pub fn chain_method_call(base_result: Collection, method_name: String, args: List(Collection), context: EvaluationContext) -> EvaluatorResult
pub fn apply_to_each(collection: Collection, method: String, args: List(Collection), context: EvaluationContext) -> EvaluatorResult
```

### 3. Built-in Function Registry
```gleam
pub fn register_all_functions(context: EvaluationContext) -> EvaluationContext {
  context
  |> register_collection_functions()
  |> register_string_functions()
  |> register_math_functions()
  |> register_datetime_functions()
  |> register_type_functions()
}
```

### 4. Context Management for Functions
```gleam
pub fn create_function_context(base_context: EvaluationContext, current_item: Option(FhirValue)) -> EvaluationContext
pub fn handle_iteration_function(collection: Collection, func_name: String, args: List(Collection), context: EvaluationContext) -> EvaluatorResult
```

## 🧪 Testing Requirements

### Basic Function Calls
```gleam
// Simple function call
let ctx = with_standard_functions(new_context(test_data))
assert evaluate_function_call("count", [], ctx) == Ok([Integer(collection_size)])

// Function with arguments
let args = [ast.StringLiteral("test")]
assert evaluate_function_call("contains", args, ctx) == Ok([Boolean(True)])
```

### Method Chaining
```gleam
// Patient.name.where(use = 'official').given[0]
let chain_result = evaluate_function_call("where", [use_official_expr], name_context)
// Should properly handle chaining through collections
```

### Argument Validation
```gleam
// Too few arguments should error
assert evaluate_function_call("substring", [], ctx) |> result.is_error()

// Wrong argument types should be handled
assert evaluate_function_call("substring", [ast.BooleanLiteral(True)], ctx) |> result.is_error()
```

## 📁 Files to Create
- `src/function_calls.gleam` - Function call evaluation
- `src/function_registry.gleam` - Function registration and resolution
- `test/function_calls_test.gleam` - Function call tests

## ✅ Success Criteria
- [ ] All function types can be called correctly
- [ ] Method chaining works through collections
- [ ] Argument validation and type checking
- [ ] Proper error handling and reporting
- [ ] Context management for nested calls