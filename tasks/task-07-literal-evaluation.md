# Task 07: Literal Evaluation and Type Handling

## 🎯 Objective
Implement comprehensive literal evaluation with proper type construction and validation.

## 📋 Requirements

### 1. Primitive Literals
```gleam
pub fn evaluate_boolean(value: Bool) -> Collection
pub fn evaluate_string(value: String) -> Collection  
pub fn evaluate_integer(value: Int) -> Collection
pub fn evaluate_decimal(value: Float) -> Collection
```

### 2. Date/Time Literals
```gleam
pub fn evaluate_date(value: String) -> Result(Collection, EvaluationError)
pub fn evaluate_datetime(value: String) -> Result(Collection, EvaluationError)
pub fn evaluate_time(value: String) -> Result(Collection, EvaluationError)
pub fn parse_iso_date(date_str: String) -> Result(FhirValue, String)
```

### 3. Quantity Literals
```gleam
pub fn evaluate_quantity(value: Float, unit: String) -> Result(Collection, EvaluationError)
pub fn validate_ucum_unit(unit: String) -> Bool
```

## 🧪 Testing Requirements
Test all literal types for correctness and validation.

## 📁 Files to Create
- Extend `src/literals.gleam`
- `test/literals_test.gleam`

## ✅ Success Criteria
- [ ] All literal types supported
- [ ] Date/time validation
- [ ] UCUM unit support
- [ ] Error handling for invalid formats