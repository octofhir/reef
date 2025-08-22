# Task 01: FHIR Schema Foundation

## 🎯 Objective
Implement the foundational types, schema definitions, and core structures for FHIRSchema processing.

## 📋 Requirements

### 1. Core FHIRSchema Types
```gleam
pub type FhirSchema {
  FhirSchema(
    url: String,
    name: String,
    base_definition: Option(String),
    type_: String,
    derivation: Option(String),
    elements: Dict(String, SchemaElement),
    constraints: List(SchemaConstraint),
    bindings: List(TerminologyBinding),
  )
}

pub type SchemaElement {
  SchemaElement(
    id: String,
    path: String,
    min: Int,
    max: String, // "*" for unbounded
    types: List(ElementType),
    constraints: List(ElementConstraint),
    binding: Option(TerminologyBinding),
    fixed_value: Option(FhirValue),
    pattern_value: Option(FhirValue),
  )
}

pub type ElementType {
  ElementType(
    code: String,
    profile: Option(String),
    target_profile: Option(String),
    aggregation: List(String),
  )
}
```

### 2. StructureDefinition Types
```gleam
pub type StructureDefinition {
  StructureDefinition(
    url: String,
    name: String,
    title: Option(String),
    status: String,
    kind: String,
    abstract_: Bool,
    base_definition: Option(String),
    type_: String,
    derivation: Option(String),
    snapshot: Option(ElementDefinitionSnapshot),
    differential: Option(ElementDefinitionDifferential),
  )
}

pub type ElementDefinitionSnapshot {
  ElementDefinitionSnapshot(
    elements: List(ElementDefinition),
  )
}

pub type ElementDefinition {
  ElementDefinition(
    id: String,
    path: String,
    min: Int,
    max: String,
    types: List(TypeRef),
    binding: Option(ElementBinding),
    constraints: List(ElementConstraint),
    fixed: Option(FhirValue),
    pattern: Option(FhirValue),
  )
}
```

### 3. Constraint System
```gleam
pub type SchemaConstraint {
  CardinalityConstraint(path: String, min: Int, max: String)
  TypeConstraint(path: String, allowed_types: List(String))
  ValueConstraint(path: String, constraint_type: ValueConstraintType)
  ReferenceConstraint(path: String, target_profiles: List(String))
  SlicingConstraint(path: String, slicing: SlicingDefinition)
}

pub type ValueConstraintType {
  FixedValue(value: FhirValue)
  PatternValue(pattern: FhirValue)
  ValueSet(binding: TerminologyBinding)
  Invariant(expression: String, description: String)
}

pub type ElementConstraint {
  MinLength(length: Int)
  MaxLength(length: Int)
  Pattern(regex: String)
  FhirPathConstraint(expression: String, description: String)
}
```

### 4. Terminology Bindings
```gleam
pub type TerminologyBinding {
  TerminologyBinding(
    strength: BindingStrength,
    value_set: String,
    description: Option(String),
  )
}

pub type BindingStrength {
  Required
  Extensible
  Preferred
  Example
}
```

### 5. Validation Types
```gleam
pub type ValidationIssue {
  ValidationIssue(
    severity: IssueSeverity,
    code: String,
    message: String,
    path: Option(String),
    expression: Option(String),
  )
}

pub type IssueSeverity {
  Fatal
  Error
  Warning
  Information
}

pub type ValidationResult {
  ValidationResult(
    valid: Bool,
    issues: List(ValidationIssue),
  )
}
```

## 🧪 Testing Requirements

### Schema Type Tests
```gleam
pub fn fhir_schema_creation_test() {
  let schema = FhirSchema(
    url: "http://hl7.org/fhir/StructureDefinition/Patient",
    name: "Patient",
    base_definition: option.Some("http://hl7.org/fhir/StructureDefinition/DomainResource"),
    type_: "Patient",
    derivation: option.Some("specialization"),
    elements: dict.new(),
    constraints: [],
    bindings: [],
  )
  
  schema.url |> should.equal("http://hl7.org/fhir/StructureDefinition/Patient")
  schema.name |> should.equal("Patient")
}

pub fn schema_element_test() {
  let element = SchemaElement(
    id: "Patient.active",
    path: "Patient.active",
    min: 0,
    max: "1",
    types: [ElementType("boolean", option.None, option.None, [])],
    constraints: [],
    binding: option.None,
    fixed_value: option.None,
    pattern_value: option.None,
  )
  
  element.path |> should.equal("Patient.active")
  element.min |> should.equal(0)
  element.max |> should.equal("1")
}
```

### Constraint Tests
```gleam
pub fn cardinality_constraint_test() {
  let constraint = CardinalityConstraint("Patient.name", 1, "*")
  
  case constraint {
    CardinalityConstraint(path, min, max) -> {
      path |> should.equal("Patient.name")
      min |> should.equal(1)
      max |> should.equal("*")
    }
    _ -> should.fail()
  }
}

pub fn value_constraint_test() {
  let fixed_value = value.String("active")
  let constraint = ValueConstraint("Patient.status", FixedValue(fixed_value))
  
  case constraint {
    ValueConstraint(path, FixedValue(val)) -> {
      path |> should.equal("Patient.status")
      val |> should.equal(fixed_value)
    }
    _ -> should.fail()
  }
}
```

### Validation Issue Tests
```gleam
pub fn validation_issue_creation_test() {
  let issue = ValidationIssue(
    severity: Error,
    code: "structure",
    message: "Required element missing",
    path: option.Some("Patient.name"),
    expression: option.Some("Patient.name.exists()"),
  )
  
  issue.severity |> should.equal(Error)
  issue.code |> should.equal("structure")
  issue.message |> should.equal("Required element missing")
}
```

## 📁 Files to Create
- `src/types.gleam` - Core FHIRSchema types
- `src/structure_definition.gleam` - StructureDefinition types
- `src/constraints.gleam` - Constraint system types
- `src/validation.gleam` - Validation result types
- `src/terminology.gleam` - Terminology binding types
- `test/types_test.gleam` - Core type tests
- `test/constraints_test.gleam` - Constraint tests
- `test/validation_test.gleam` - Validation type tests

## 🔗 Dependencies
- `gleam/dict` for element collections
- `gleam/option` for optional values
- `gleam/json` for JSON serialization
- Local `value` module for FHIR values

## ✅ Success Criteria
- [ ] All core FHIRSchema types defined
- [ ] StructureDefinition representation complete
- [ ] Comprehensive constraint system
- [ ] Validation framework types
- [ ] Terminology binding support
- [ ] JSON serialization/deserialization
- [ ] All tests passing
- [ ] Clear separation for future migration

## 📊 Validation
- Types can represent all FHIR StructureDefinition features
- Constraint system handles complex FHIR rules
- Validation results provide actionable feedback
- JSON roundtrip maintains data integrity
- Memory usage is efficient for large schemas