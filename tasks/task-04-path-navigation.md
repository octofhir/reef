# Task 04: Path Navigation and Property Access

## 🎯 Objective
Implement path navigation and property access for traversing FHIR resources and complex data structures.

## 📋 Requirements

### 1. Path Navigation Core
```gleam
pub fn navigate_path(base: FhirValue, path: String) -> Result(Collection, EvaluationError)
pub fn navigate_identifier(name: String, context: EvaluationContext) -> Result(Collection, EvaluationError)
pub fn get_property(object: FhirValue, property: String) -> Result(FhirValue, EvaluationError)
pub fn get_array_elements(array: FhirValue) -> Result(Collection, EvaluationError)
```

### 2. Property Access Patterns
Handle different access patterns:
```gleam
// Simple property access: name
// Array property access: name.given (each name's given property)
// Nested property access: Patient.name.given.family
// Root context access: starting from current context
// Collection flattening: automatic collection unwrapping
```

### 3. Index Operations
```gleam
pub fn apply_index(collection: Collection, index_expr: ast.Expression, context: EvaluationContext) -> Result(Collection, EvaluationError)
pub fn get_by_index(collection: Collection, index: Int) -> Result(FhirValue, EvaluationError)
pub fn slice_collection(collection: Collection, start: Int, end: Option(Int)) -> Collection
```

### 4. Type Polymorphism
Handle polymorphic types in FHIR:
```gleam
pub fn resolve_polymorphic_property(value: FhirValue, property: String) -> Result(Collection, EvaluationError)
pub fn match_type_suffix(property: String, value_type: String) -> Bool
```

## 🧪 Testing Requirements

### Property Access Tests
```gleam
// Simple property access
let patient = Object(dict.from_list([#("name", String("John"))]))
assert get_property(patient, "name") == Ok(String("John"))

// Nested object access
let complex = Object(dict.from_list([
  #("name", Object(dict.from_list([#("given", String("John"))])))
]))
assert navigate_path(complex, "name") == Ok([Object(...)])
```

### Array Navigation Tests
```gleam
// Array element access
let names = Array([String("John"), String("Jane")])
assert get_array_elements(names) == Ok([String("John"), String("Jane")])

// Index access
assert get_by_index([String("a"), String("b"), String("c")], 1) == Ok(String("b"))
```

### FHIR Resource Tests
```gleam
// Patient.name navigation
let patient = parse_fhir_resource(patient_json)
let name_result = navigate_path(patient, "name")
// Should return collection of HumanName objects
```

## 📁 Files to Create
- `src/navigation.gleam` - Path navigation implementation
- `src/indexing.gleam` - Index operation handlers  
- `test/navigation_test.gleam` - Path navigation tests
- `test/indexing_test.gleam` - Index operation tests

## ✅ Success Criteria
- [ ] Simple property access works
- [ ] Nested path navigation works
- [ ] Array element access and indexing
- [ ] Collection flattening behavior
- [ ] Polymorphic type handling
- [ ] Integration with FHIR resources

## 📊 Validation
Test against `test-cases/indexer.json`, `test-cases/polymorphics.json`