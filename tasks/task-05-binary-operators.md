# Task 05: Binary Operators Implementation

## 🎯 Objective
Implement all binary operators (arithmetic, comparison, logical) with proper type handling and collection semantics.

## 📋 Requirements

### 1. Arithmetic Operators
```gleam
pub fn add_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
pub fn subtract_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
pub fn multiply_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)  
pub fn divide_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
pub fn modulo_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
```

### 2. Comparison Operators
```gleam
pub fn equal_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
pub fn not_equal_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
pub fn less_than_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
pub fn greater_than_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
```

### 3. Logical Operators
```gleam
pub fn and_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
pub fn or_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
pub fn implies_operation(left: Collection, right: Collection) -> Result(Collection, EvaluationError)
```

### 4. Type Operators
```gleam
pub fn is_operation(value: Collection, type_name: String) -> Result(Collection, EvaluationError>
pub fn as_operation(value: Collection, type_name: String) -> Result(Collection, EvaluationError>
```

### 5. Collection Semantics
Handle singleton evaluation and empty propagation:
```gleam
// Singleton evaluation: collections with single items treated as scalars
// Empty propagation: operations with empty collections return empty
// Type promotion: automatic type conversion where appropriate
```

## 🧪 Testing Requirements

### Arithmetic Tests
```gleam
assert add_operation([Integer(2)], [Integer(3)]) == Ok([Integer(5)])
assert divide_operation([Integer(10)], [Integer(3)]) == Ok([Decimal(3.333...)])
```

### Comparison Tests  
```gleam
assert equal_operation([String("test")], [String("test")]) == Ok([Boolean(True)])
assert greater_than_operation([Integer(5)], [Integer(3)]) == Ok([Boolean(True)])
```

### Logical Tests
```gleam
assert and_operation([Boolean(True)], [Boolean(False)]) == Ok([Boolean(False)])
assert implies_operation([Boolean(False)], [Boolean(True)]) == Ok([Boolean(True)])
```

## 📁 Files to Create
- `src/operators.gleam` - Binary operator implementations
- `test/operators_test.gleam` - Operator tests

## ✅ Success Criteria
- [ ] All binary operators implemented
- [ ] Proper type conversions
- [ ] Collection singleton evaluation
- [ ] Empty collection handling
- [ ] Comprehensive test coverage

## 📊 Validation
Test against `test-cases/equality.json`, `test-cases/greater-than.json`, `test-cases/plus.json`, etc.