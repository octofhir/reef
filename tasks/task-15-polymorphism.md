# Task 15: Complex Type Handling and Polymorphism

## 🎯 Objective
Implement support for FHIR polymorphic types, inheritance, and complex type handling.

## 📋 Requirements

### 1. Polymorphic Type Resolution
```gleam
pub fn resolve_polymorphic_property(resource: FhirValue, property: String) -> Result(Collection, EvaluationError)
pub fn match_polymorphic_suffix(property: String, available_types: List(String)) -> Option(String)
pub fn get_type_from_property(property: String) -> Option(String)
```

### 2. Type Inheritance Support  
```gleam
pub fn is_subtype_of(child_type: String, parent_type: String) -> Bool
pub fn get_type_hierarchy(type_name: String) -> List(String)
pub fn resolve_type_cast(value: FhirValue, target_type: String) -> Result(FhirValue, EvaluationError)
```

### 3. Resource Type Handling
```gleam
pub fn get_resource_type(resource: FhirValue) -> Result(String, EvaluationError)
pub fn validate_resource_type(resource: FhirValue, expected_type: String) -> Bool
pub fn extract_resource_properties(resource: FhirValue) -> Dict(String, FhirValue)
```

### 4. Extension Handling
```gleam
pub fn resolve_extension(resource: FhirValue, url: String) -> Result(Collection, EvaluationError)
pub fn get_extension_value(extension: FhirValue) -> Result(FhirValue, EvaluationError)
```

## 🧪 Testing Requirements

### Polymorphic Property Tests
```gleam
// valueString, valueInteger, etc.
let observation = parse_fhir_resource(observation_json)
assert resolve_polymorphic_property(observation, "value") == Ok([String("test-value")])

// Should match valueString if that's what exists
assert match_polymorphic_suffix("value", ["valueString", "valueInteger"]) == Some("valueString")
```

### Type Hierarchy Tests
```gleam
// DomainResource is subtype of Resource
assert is_subtype_of("Patient", "DomainResource") == True  
assert is_subtype_of("Patient", "Resource") == True
assert is_subtype_of("Patient", "Observation") == False

// Type casting
let patient = parse_fhir_resource(patient_json)
assert resolve_type_cast(patient, "DomainResource") |> result.is_ok()
assert resolve_type_cast(patient, "Observation") |> result.is_error()
```

### Extension Tests
```gleam
// Patient extension access
let patient_with_extensions = parse_fhir_resource(patient_extensions_json)
let birth_place = resolve_extension(patient_with_extensions, "http://hl7.org/fhir/StructureDefinition/birthPlace")
assert result.is_ok(birth_place)
```

## 📁 Files to Create
- `src/polymorphism.gleam` - Polymorphic type handling
- `src/type_hierarchy.gleam` - Type inheritance system
- `src/extensions.gleam` - FHIR extension support
- `test/polymorphism_test.gleam` - Polymorphism tests

## ✅ Success Criteria
- [ ] Polymorphic property resolution works
- [ ] Type hierarchy and inheritance supported
- [ ] FHIR extension access implemented
- [ ] Complex resource navigation
- [ ] Performance optimized for type checking