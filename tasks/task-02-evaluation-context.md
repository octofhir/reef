# Task 02: Evaluation Context and Variable Management

## 🎯 Objective
Implement the evaluation context system for managing variables, scoping, and execution state during FHIRPath expression evaluation.

## 📋 Requirements

### 1. Evaluation Context
Create context management system:

```gleam
pub type EvaluationContext {
  EvaluationContext(
    // Current focus/root data
    root: FhirValue,
    current: FhirValue,
    
    // Variable bindings
    variables: Dict(String, FhirValue),
    
    // Iteration context
    this_binding: Option(FhirValue),
    index_binding: Option(Int),
    
    // Function resolution
    functions: Dict(String, Function),
    
    // Debugging/tracing
    trace_enabled: Bool,
    call_stack: List(String)
  )
}

pub type Function = fn(List(FhirValue), EvaluationContext) -> Result(Collection, EvaluationError)
```

### 2. Context Operations
Implement context manipulation:

```gleam
// Context creation
pub fn new_context(root: FhirValue) -> EvaluationContext
pub fn with_current(context: EvaluationContext, current: FhirValue) -> EvaluationContext

// Variable management
pub fn define_variable(context: EvaluationContext, name: String, value: FhirValue) -> EvaluationContext
pub fn get_variable(context: EvaluationContext, name: String) -> Result(FhirValue, String)
pub fn has_variable(context: EvaluationContext, name: String) -> Bool

// Iteration context
pub fn with_iteration(context: EvaluationContext, this: FhirValue, index: Int) -> EvaluationContext
pub fn get_this(context: EvaluationContext) -> Option(FhirValue)
pub fn get_index(context: EvaluationContext) -> Option(Int)
```

### 3. Built-in Functions Registration
System for registering and resolving functions:

```gleam
pub fn register_function(context: EvaluationContext, name: String, func: Function) -> EvaluationContext
pub fn resolve_function(context: EvaluationContext, name: String) -> Result(Function, String)

// Pre-registered functions
pub fn with_standard_functions(context: EvaluationContext) -> EvaluationContext
```

### 4. Error Handling
Comprehensive error system:

```gleam
pub type EvaluationError {
  TypeError(message: String, context: String)
  RuntimeError(message: String, context: String)  
  UnknownFunction(name: String)
  UnknownVariable(name: String)
  InvalidArguments(function: String, expected: Int, actual: Int)
  PathNavigationError(path: String, message: String)
}

pub fn format_error(error: EvaluationError, context: EvaluationContext) -> String
```

## 🧪 Testing Requirements

### Unit Tests
- Context creation and manipulation
- Variable scoping and resolution
- Iteration context handling
- Function registration and resolution
- Error generation and formatting

### Test Cases
```gleam
// Variable management
let ctx = new_context(Boolean(True))
let ctx2 = define_variable(ctx, "myVar", String("test"))
assert get_variable(ctx2, "myVar") == Ok(String("test"))

// Iteration context
let ctx3 = with_iteration(ctx2, Integer(42), 5)
assert get_this(ctx3) == Some(Integer(42))
assert get_index(ctx3) == Some(5)

// Function resolution
let ctx4 = register_function(ctx3, "testFunc", test_function)
assert resolve_function(ctx4, "testFunc") |> result.is_ok()
```

## 📁 Files to Create
- `src/context.gleam` - Evaluation context implementation
- `src/error.gleam` - Error types and formatting
- `test/context_test.gleam` - Context management tests

## 🔗 Dependencies
- `gleam/dict` for variable storage
- `gleam/option` for optional bindings
- `gleam/result` for error handling

## ✅ Success Criteria
- [x] Context creation and manipulation works
- [x] Variable scoping handles nested contexts
- [x] Iteration bindings work correctly
- [x] Function registration/resolution works
- [x] Error handling provides useful diagnostics
- [x] Performance suitable for deep nesting

## 📊 Validation
Test against `test-cases/define-variable.json` and `test-cases/dollar.json` for variable handling correctness.

## 🎯 Implementation Status
**COMPLETED** ✅ - All requirements implemented and tested (39 tests passing)

### Files Created:
- `src/context.gleam` - Evaluation context implementation
- `src/error.gleam` - Error types and formatting
- `test/context_test.gleam` - Context management tests
- `test/error_test.gleam` - Error handling tests

### Key Features Implemented:
- Complete EvaluationContext system with root/current management
- Variable binding and resolution with proper scoping
- Iteration context support ($this and $index bindings)
- Function registration and resolution system
- Comprehensive error types with detailed formatting
- Call stack management for debugging
- Context nesting and variable merging capabilities