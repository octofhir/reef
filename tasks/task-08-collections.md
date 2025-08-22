# Task 08: Index and Collection Operations

## 🎯 Objective
Implement collection indexing, slicing, and manipulation operations.

## 📋 Requirements

### 1. Index Operations
```gleam
pub fn evaluate_index(base: Collection, index: Collection) -> Result(Collection, EvaluationError)
pub fn get_item_at_index(collection: Collection, index: Int) -> Result(FhirValue, EvaluationError)
pub fn validate_index(index: Int, collection_size: Int) -> Result(Int, EvaluationError)
```

### 2. Collection Literals
```gleam
pub fn evaluate_collection_literal(items: List(ast.Expression), context: EvaluationContext) -> Result(Collection, EvaluationError)
pub fn evaluate_empty_collection() -> Collection
```

### 3. Collection Utilities
```gleam
pub fn flatten_collections(collections: List(Collection)) -> Collection
pub fn ensure_singleton(collection: Collection) -> Result(FhirValue, EvaluationError)
pub fn collection_to_boolean(collection: Collection) -> Bool
```

## 🧪 Testing Requirements
```gleam
// Index access
assert evaluate_index([String("a"), String("b")], [Integer(1)]) == Ok([String("b")])

// Collection literals  
let items = [ast.IntegerLiteral(1), ast.IntegerLiteral(2)]
assert evaluate_collection_literal(items, ctx) == Ok([Integer(1), Integer(2)])
```

## 📁 Files to Create
- `src/collections.gleam`
- `test/collections_test.gleam`

## ✅ Success Criteria
- [ ] Index operations with bounds checking
- [ ] Collection literal construction
- [ ] Proper error handling for invalid indices
- [ ] Collection flattening and manipulation