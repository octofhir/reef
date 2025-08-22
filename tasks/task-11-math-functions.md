# Task 11: Mathematical Functions Implementation

## 🎯 Objective
Implement mathematical and numerical functions for FHIRPath expressions.

## 📋 Requirements

### 1. Basic Math Functions
```gleam
pub fn abs_func(number: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn ceiling_func(number: Collection, context: EvaluationContext) -> EvaluatorResult  
pub fn floor_func(number: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn round_func(number: Collection, precision: Option(Collection), context: EvaluationContext) -> EvaluatorResult
pub fn truncate_func(number: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 2. Advanced Math Functions
```gleam
pub fn sqrt_func(number: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn power_func(base: Collection, exponent: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn exp_func(number: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn ln_func(number: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn log_func(number: Collection, base: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 3. Aggregate Functions
```gleam
pub fn sum_func(numbers: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn min_func(numbers: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn max_func(numbers: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn avg_func(numbers: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 4. Precision and Boundary Functions
```gleam
pub fn precision_func(number: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn low_boundary_func(number: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn high_boundary_func(number: Collection, context: EvaluationContext) -> EvaluatorResult
```

## 🧪 Testing Requirements

### Basic Math Tests
```gleam
// abs() function
assert abs_func([Integer(-5)], ctx) == Ok([Integer(5)])
assert abs_func([Decimal(-3.14)], ctx) == Ok([Decimal(3.14)])

// ceiling/floor functions
assert ceiling_func([Decimal(3.2)], ctx) == Ok([Integer(4)])
assert floor_func([Decimal(3.8)], ctx) == Ok([Integer(3)])

// round function with precision
assert round_func([Decimal(3.14159)], Some([Integer(2)]), ctx) == Ok([Decimal(3.14)])
```

### Advanced Math Tests
```gleam
// sqrt() function  
assert sqrt_func([Integer(9)], ctx) == Ok([Decimal(3.0)])
assert sqrt_func([Integer(-1)], ctx) |> result.is_error() // Should error

// power() function
assert power_func([Integer(2)], [Integer(3)], ctx) == Ok([Integer(8)])
assert power_func([Decimal(2.0)], [Decimal(0.5)], ctx) == Ok([Decimal(1.414...)])
```

### Aggregate Tests
```gleam
// sum() function
let numbers = [Integer(1), Integer(2), Integer(3), Integer(4)]
assert sum_func(numbers, ctx) == Ok([Integer(10)])

// min/max functions
assert min_func(numbers, ctx) == Ok([Integer(1)])
assert max_func(numbers, ctx) == Ok([Integer(4)])

// avg() function  
assert avg_func(numbers, ctx) == Ok([Decimal(2.5)])
```

### Edge Cases
```gleam
// Division by zero
assert log_func([Integer(10)], [Integer(0)], ctx) |> result.is_error()

// Empty collections
assert sum_func([], ctx) == Ok([])
assert max_func([], ctx) == Ok([])

// Mixed number types
let mixed = [Integer(1), Decimal(2.5), Integer(3)]
assert sum_func(mixed, ctx) == Ok([Decimal(6.5)])
```

## 📁 Files to Create
- `src/functions/math.gleam` - Mathematical function implementations
- `test/functions/math_test.gleam` - Math function tests

## 🔗 Dependencies
- `gleam/float` for floating-point operations
- `gleam/int` for integer operations  
- Custom math utilities for advanced functions

## ✅ Success Criteria
- [ ] All mathematical functions implemented
- [ ] Proper number type handling (Integer, Decimal, Quantity)
- [ ] Error handling for invalid operations
- [ ] Precision handling for decimal operations
- [ ] Performance optimized for large collections
- [ ] FHIR Quantity unit handling where applicable

## 📊 Validation
Test against JSON test cases:
- `test-cases/abs.json`
- `test-cases/ceiling.json`
- `test-cases/floor.json`
- `test-cases/round.json`
- `test-cases/sqrt.json`
- `test-cases/power.json`
- `test-cases/aggregate.json`