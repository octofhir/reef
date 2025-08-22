# Task 01: Core Value System and Collection Handling

## 🎯 Objective
Implement the foundational value system for FHIRPath evaluation, including collection semantics and FHIR data types.

## 📋 Requirements

### 1. Value Types
Create comprehensive value system supporting all FHIR data types:

```gleam
pub type FhirValue {
  // Primitive types
  Boolean(Bool)
  String(String)
  Integer(Int)
  Decimal(Float)
  Date(String)  // ISO 8601 date
  DateTime(String)  // ISO 8601 datetime
  Time(String)  // ISO 8601 time
  
  // Quantity with unit
  Quantity(value: Float, unit: String)
  
  // Complex types
  Object(properties: Dict(String, FhirValue))
  Array(items: List(FhirValue))
  
  // Special values
  Null
  Empty
}

pub type Collection = List(FhirValue)
```

### 2. Collection Operations
Implement core collection semantics:

```gleam
// Collection creation and manipulation
pub fn singleton(value: FhirValue) -> Collection
pub fn empty_collection() -> Collection
pub fn append(collection: Collection, value: FhirValue) -> Collection
pub fn concat(c1: Collection, c2: Collection) -> Collection

// Collection predicates
pub fn is_empty(collection: Collection) -> Bool
pub fn is_singleton(collection: Collection) -> Bool
pub fn count(collection: Collection) -> Int

// Collection access
pub fn first(collection: Collection) -> Result(FhirValue, Nil)
pub fn last(collection: Collection) -> Result(FhirValue, Nil)
pub fn get_at(collection: Collection, index: Int) -> Result(FhirValue, Nil)
```

### 3. Type System
Implement type checking and conversions:

```gleam
pub fn get_type(value: FhirValue) -> String
pub fn is_type(value: FhirValue, type_name: String) -> Bool
pub fn can_convert_to(value: FhirValue, target_type: String) -> Bool
pub fn convert_to(value: FhirValue, target_type: String) -> Result(FhirValue, String)
```

### 4. JSON Integration
Handle conversion between FHIR JSON and FhirValue:

```gleam
pub fn from_json(json: Json) -> Result(FhirValue, String)
pub fn to_json(value: FhirValue) -> Json
pub fn parse_fhir_resource(json_string: String) -> Result(FhirValue, String)
```

## 🧪 Testing Requirements

### Unit Tests
- All value type constructors and accessors
- Collection operation correctness
- Type checking and conversion logic
- JSON serialization/deserialization
- Edge cases (null, empty, nested structures)

### Test Cases
```gleam
// Collection semantics
assert singleton(Boolean(True)) == [Boolean(True)]
assert is_singleton([String("test")]) == True
assert count([Integer(1), Integer(2)]) == 2

// Type system
assert get_type(Boolean(True)) == "Boolean"
assert can_convert_to(String("42"), "Integer") == True
assert convert_to(String("42"), "Integer") == Ok(Integer(42))

// JSON integration
let json = "{\"active\": true, \"name\": \"John\"}"
let parsed = parse_fhir_resource(json)
assert parsed.active == Boolean(True)
```

## 📁 Files to Create
- `src/value.gleam` - Core value types and operations
- `src/json.gleam` - JSON integration utilities  
- `test/value_test.gleam` - Comprehensive value system tests

## 🔗 Dependencies
- `gleam/json` for JSON handling
- `gleam/dict` for object properties
- `gleam/list` for collection operations

## ✅ Success Criteria
- [x] All FHIR primitive types supported
- [x] Collection operations work correctly
- [x] Type system handles conversions properly
- [x] JSON integration handles FHIR resources
- [x] 100% test coverage for all operations
- [x] Performance acceptable for large collections

## 📊 Validation
Test against `test-cases/basics.json`, `test-cases/literals.json`, and `test-cases/types.json` to ensure foundational correctness.

## 🎯 Implementation Status
**COMPLETED** ✅ - All requirements implemented and tested (51 tests passing)

### Files Created:
- `src/value.gleam` - Core value types and operations
- `src/fhir_json.gleam` - JSON integration utilities  
- `test/value_test.gleam` - Comprehensive value system tests

### Key Features Implemented:
- Complete FhirValue type system with all FHIR primitives
- Collection operations (singleton, append, concat, access)
- Type checking and conversion system
- Basic JSON integration for FHIR resources
- Comprehensive test coverage with 51 test cases