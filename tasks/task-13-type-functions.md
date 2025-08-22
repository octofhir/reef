# Task 13: Type Functions Implementation

## 🎯 Objective
Implement type checking, conversion, and introspection functions for FHIRPath.

## 📋 Requirements

### 1. Type Checking Functions
```gleam
pub fn is_func(value: Collection, type_name: String, context: EvaluationContext) -> EvaluatorResult
pub fn as_func(value: Collection, type_name: String, context: EvaluationContext) -> EvaluatorResult  
pub fn type_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 2. Type Conversion Functions
```gleam
pub fn to_boolean_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn to_string_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn to_integer_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn to_decimal_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn to_long_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 3. Type Validation Functions  
```gleam
pub fn converts_to_boolean_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn converts_to_integer_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn converts_to_decimal_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn converts_to_string_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn converts_to_datetime_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 4. Type Introspection
```gleam
pub fn children_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn descendants_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn conformsTo_func(value: Collection, profile: Collection, context: EvaluationContext) -> EvaluatorResult
```

## 🧪 Testing Requirements

### Type Checking Tests
```gleam
// is() function
assert is_func([Integer(42)], "Integer", ctx) == Ok([Boolean(True)])
assert is_func([String("test")], "Integer", ctx) == Ok([Boolean(False)])
assert is_func([Boolean(True)], "Boolean", ctx) == Ok([Boolean(True)])

// type() function  
assert type_func([Integer(42)], ctx) == Ok([String("System.Integer")])
assert type_func([String("test")], ctx) == Ok([String("System.String")])
```

### Type Conversion Tests
```gleam
// to_string() conversions
assert to_string_func([Integer(42)], ctx) == Ok([String("42")])
assert to_string_func([Boolean(True)], ctx) == Ok([String("true")])
assert to_string_func([Decimal(3.14)], ctx) == Ok([String("3.14")])

// to_integer() conversions
assert to_integer_func([String("42")], ctx) == Ok([Integer(42)])
assert to_integer_func([Decimal(3.8)], ctx) == Ok([Integer(3)]) // Truncation
assert to_integer_func([Boolean(True)], ctx) == Ok([Integer(1)])

// to_boolean() conversions
assert to_boolean_func([Integer(1)], ctx) == Ok([Boolean(True)])
assert to_boolean_func([Integer(0)], ctx) == Ok([Boolean(False)])
assert to_boolean_func([String("true")], ctx) == Ok([Boolean(True)])
assert to_boolean_func([String("")], ctx) == Ok([Boolean(False)])
```

### Conversion Validation Tests
```gleam  
// converts_to_*() functions
assert converts_to_integer_func([String("42")], ctx) == Ok([Boolean(True)])
assert converts_to_integer_func([String("abc")], ctx) == Ok([Boolean(False)])
assert converts_to_boolean_func([Integer(1)], ctx) == Ok([Boolean(True)])
assert converts_to_decimal_func([String("3.14")], ctx) == Ok([Boolean(True)])
```

### Type Cast Tests
```gleam
// as() function - safe casting
assert as_func([Integer(42)], "System.String", ctx) == Ok([String("42")])
assert as_func([String("not-a-number")], "System.Integer", ctx) == Ok([]) // Empty on failed cast

// Complex type casting
let patient = Object(dict.from_list([#("resourceType", String("Patient"))]))
assert as_func([patient], "Patient", ctx) == Ok([patient])
assert as_func([patient], "Observation", ctx) == Ok([]) // Wrong type returns empty
```

### Edge Cases
```gleam
// Empty collections
assert type_func([], ctx) == Ok([])
assert to_string_func([], ctx) == Ok([])

// Null values
assert converts_to_integer_func([Null], ctx) == Ok([Boolean(False)])

// Invalid conversions that should error vs return empty
assert to_integer_func([String("not-a-number")], ctx) |> result.is_error()
```

## 📁 Files to Create
- `src/functions/types.gleam` - Type function implementations
- `src/type_system.gleam` - Type checking and conversion utilities
- `test/functions/types_test.gleam` - Type function tests

## 🔗 Dependencies
- `src/value.gleam` - Core value type system
- Type conversion utilities
- FHIR type definitions and validation

## ✅ Success Criteria
- [ ] All type functions implemented correctly
- [ ] Comprehensive type conversion matrix
- [ ] FHIR resource type validation
- [ ] Proper error vs empty collection handling  
- [ ] Performance optimized for type checking
- [ ] Support for complex and primitive types

## 📊 Validation
Test against JSON test cases:
- `test-cases/types.json`
- `test-cases/type.json`
- `test-cases/to-string.json`
- `test-cases/to-integer.json`
- `test-cases/to-decimal.json`
- `test-cases/converts-to-long.json`
- `test-cases/conforms-to.json`