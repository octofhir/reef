# Task 06: Unary Operators and Parentheses

## 🎯 Objective
Implement unary operators and parenthesized expression handling.

## 📋 Requirements

### 1. Unary Operators
```gleam
pub fn unary_plus_operation(operand: Collection) -> Result(Collection, EvaluationError)
pub fn unary_minus_operation(operand: Collection) -> Result(Collection, EvaluationError)  
pub fn not_operation(operand: Collection) -> Result(Collection, EvaluationError)
```

### 2. Type Handling
- Plus: numeric types only
- Minus: numeric types only, negate values
- Not: boolean logic with truthiness rules

## 🧪 Testing Requirements
```gleam
assert unary_minus_operation([Integer(5)]) == Ok([Integer(-5)])
assert not_operation([Boolean(True)]) == Ok([Boolean(False)])
```

## 📁 Files to Create
- Add to `src/operators.gleam`
- Add to `test/operators_test.gleam`

## ✅ Success Criteria
- [ ] All unary operators work correctly
- [ ] Proper type validation
- [ ] Collection handling
- [ ] Parentheses preserve order of operations