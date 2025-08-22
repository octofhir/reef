# Task 10: String Functions Implementation

## 🎯 Objective
Implement comprehensive string manipulation functions for FHIRPath.

## 📋 Requirements

### 1. String Testing Functions
```gleam
pub fn contains_func(string: Collection, substring: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn starts_with_func(string: Collection, prefix: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn ends_with_func(string: Collection, suffix: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn matches_func(string: Collection, regex: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 2. String Transformation Functions  
```gleam
pub fn substring_func(string: Collection, start: Collection, length: Option(Collection), context: EvaluationContext) -> EvaluatorResult
pub fn replace_func(string: Collection, pattern: Collection, replacement: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn trim_func(string: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn upper_func(string: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn lower_func(string: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 3. String Analysis Functions
```gleam
pub fn length_func(string: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn index_of_func(string: Collection, substring: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn split_func(string: Collection, delimiter: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn join_func(collection: Collection, separator: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 4. Encoding Functions
```gleam
pub fn encode_func(string: Collection, encoding: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn decode_func(string: Collection, encoding: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn escape_func(string: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn unescape_func(string: Collection, context: EvaluationContext) -> EvaluatorResult
```

## 🧪 Testing Requirements

### String Operations Tests
```gleam
// contains() function
assert contains_func([String("hello world")], [String("world")], ctx) == Ok([Boolean(True)])
assert contains_func([String("hello")], [String("xyz")], ctx) == Ok([Boolean(False)])

// substring() function
assert substring_func([String("hello")], [Integer(1)], Some([Integer(3)]), ctx) == Ok([String("ell")])

// length() function
assert length_func([String("hello")], ctx) == Ok([Integer(5)])
```

### Pattern Matching Tests
```gleam
// matches() function with regex
assert matches_func([String("abc123")], [String("[0-9]+")], ctx) == Ok([Boolean(True)])

// split() function  
assert split_func([String("a,b,c")], [String(",")], ctx) == Ok([String("a"), String("b"), String("c")])
```

### Edge Cases
```gleam
// Empty string handling
assert length_func([String("")], ctx) == Ok([Integer(0)])
assert substring_func([String("test")], [Integer(10)], None, ctx) == Ok([String("")])

// Null/empty collection propagation
assert contains_func([], [String("test")], ctx) == Ok([])
```

## 📁 Files to Create
- `src/functions/string.gleam` - String function implementations
- `test/functions/string_test.gleam` - String function tests

## 🔗 Dependencies
- `gleam/string` for basic string operations
- `gleam/regex` for pattern matching
- `gleam/list` for split/join operations

## ✅ Success Criteria
- [ ] All string functions implemented correctly
- [ ] Regex pattern matching support
- [ ] Unicode string handling
- [ ] Proper empty/null collection handling
- [ ] Performance optimized for large strings
- [ ] Comprehensive test coverage

## 📊 Validation
Test against JSON test cases:
- `test-cases/contains-string.json`
- `test-cases/starts-with.json`
- `test-cases/ends-with.json`
- `test-cases/substring.json`
- `test-cases/length.json`
- `test-cases/matches.json`
- `test-cases/replace.json`
- `test-cases/split.json`