# Task 03: Resource Validation Engine

## 🎯 Objective
Implement a comprehensive validation engine that validates FHIR resources against FHIRSchema definitions.

## 📋 Requirements

### 1. Validation Engine Core
```gleam
pub type ValidationEngine {
  ValidationEngine(
    schema_resolver: SchemaResolver,
    constraint_validator: ConstraintValidator,
    type_validator: TypeValidator,
    terminology_validator: TerminologyValidator,
    settings: ValidationSettings,
  )
}

pub type ValidationSettings {
  ValidationSettings(
    strict_mode: Bool,
    validate_terminology: Bool,
    validate_references: Bool,
    max_errors: Option(Int),
    profile_validation: ProfileValidationMode,
  )
}

pub type ProfileValidationMode {
  StrictProfile    // Must match profile exactly
  PermissiveProfile // Allow additional elements
  NoProfile        // Structure validation only
}

pub fn new_validation_engine(settings: ValidationSettings) -> ValidationEngine
pub fn validate_resource(engine: ValidationEngine, resource: FhirValue, schema: FhirSchema) -> ValidationResult
pub fn validate_against_profile(engine: ValidationEngine, resource: FhirValue, profile_url: String) -> Result(ValidationResult, ValidationError)
```

### 2. Schema Resolution
```gleam
pub type SchemaResolver {
  SchemaResolver(
    schema_cache: Dict(String, FhirSchema),
    canonical_manager: Option(CanonicalManager),
    base_schemas: Dict(String, FhirSchema),
  )
}

pub fn new_schema_resolver(canonical_manager: Option(CanonicalManager)) -> SchemaResolver
pub fn resolve_schema(resolver: SchemaResolver, url: String) -> Result(FhirSchema, SchemaResolutionError)
pub fn resolve_element_schema(resolver: SchemaResolver, base_url: String, element_path: String) -> Result(SchemaElement, SchemaResolutionError)
pub fn cache_schema(resolver: SchemaResolver, schema: FhirSchema) -> SchemaResolver
```

### 3. Type Validation
```gleam
pub type TypeValidator {
  TypeValidator(
    primitive_validators: Dict(String, PrimitiveValidator),
    complex_type_handlers: Dict(String, ComplexTypeHandler),
  )
}

pub type PrimitiveValidator = fn(FhirValue) -> Result(Nil, TypeValidationError)
pub type ComplexTypeHandler = fn(FhirValue, SchemaElement) -> Result(Nil, TypeValidationError)

pub fn validate_element_type(validator: TypeValidator, value: FhirValue, element: SchemaElement) -> Result(Nil, TypeValidationError)
pub fn validate_primitive_value(validator: TypeValidator, value: FhirValue, type_name: String) -> Result(Nil, TypeValidationError)
pub fn validate_complex_value(validator: TypeValidator, value: FhirValue, element: SchemaElement) -> Result(Nil, TypeValidationError)
```

### 4. Constraint Validation
```gleam
pub type ConstraintValidator {
  ConstraintValidator(
    cardinality_validator: CardinalityValidator,
    value_constraint_validator: ValueConstraintValidator,
    invariant_evaluator: InvariantEvaluator,
  )
}

pub fn validate_cardinality(validator: ConstraintValidator, values: List(FhirValue), element: SchemaElement) -> List(ValidationIssue)
pub fn validate_value_constraints(validator: ConstraintValidator, value: FhirValue, constraints: List(SchemaConstraint)) -> List(ValidationIssue)
pub fn evaluate_invariants(validator: ConstraintValidator, resource: FhirValue, invariants: List(String)) -> List(ValidationIssue)
```

### 5. Terminology Validation
```gleam
pub type TerminologyValidator {
  TerminologyValidator(
    value_set_resolver: ValueSetResolver,
    code_system_resolver: CodeSystemResolver,
    binding_validator: BindingValidator,
  )
}

pub type ValueSetResolver = fn(String) -> Result(ValueSet, TerminologyError)
pub type CodeSystemResolver = fn(String) -> Result(CodeSystem, TerminologyError)

pub fn validate_terminology_binding(validator: TerminologyValidator, value: FhirValue, binding: TerminologyBinding) -> Result(Nil, TerminologyValidationError)
pub fn validate_coding(validator: TerminologyValidator, coding: Coding, value_set_url: String) -> Result(Nil, TerminologyValidationError)
pub fn validate_code(validator: TerminologyValidator, code: String, code_system_url: String) -> Result(Nil, TerminologyValidationError)
```

### 6. Reference Validation
```gleam
pub type ReferenceValidator {
  ReferenceValidator(
    resource_resolver: ResourceResolver,
    profile_validator: ProfileValidator,
  )
}

pub type ResourceResolver = fn(String) -> Result(Option(FhirValue), ReferenceError)

pub fn validate_reference(validator: ReferenceValidator, reference: Reference, target_profiles: List(String)) -> Result(Nil, ReferenceValidationError)
pub fn validate_reference_integrity(validator: ReferenceValidator, reference: String) -> Result(Nil, ReferenceValidationError)
```

### 7. Validation Context
```gleam
pub type ValidationContext {
  ValidationContext(
    current_path: List(String),
    visited_resources: Set(String),
    validation_depth: Int,
    max_depth: Int,
    issues: List(ValidationIssue),
  )
}

pub fn new_validation_context(max_depth: Int) -> ValidationContext
pub fn enter_element(context: ValidationContext, element_name: String) -> ValidationContext
pub fn exit_element(context: ValidationContext) -> ValidationContext
pub fn add_issue(context: ValidationContext, issue: ValidationIssue) -> ValidationContext
pub fn current_path_string(context: ValidationContext) -> String
```

## 🧪 Testing Requirements

### Basic Validation Tests
```gleam
pub fn validate_simple_patient_test() {
  let patient = create_valid_patient_resource()
  let schema = create_patient_schema()
  let engine = new_validation_engine(default_validation_settings())
  
  let result = validate_resource(engine, patient, schema)
  result.valid |> should.be_true
  result.issues |> list.length |> should.equal(0)
}

pub fn validate_invalid_patient_test() {
  let patient = create_invalid_patient_resource() // Missing required fields
  let schema = create_patient_schema()
  let engine = new_validation_engine(default_validation_settings())
  
  let result = validate_resource(engine, patient, schema)
  result.valid |> should.be_false
  result.issues |> list.length |> should.be_greater_than(0)
}
```

### Type Validation Tests
```gleam
pub fn validate_primitive_types_test() {
  let validator = create_test_type_validator()
  
  // Valid string
  validate_primitive_value(validator, value.String("test"), "string")
  |> should.be_ok
  
  // Invalid string (number passed)
  validate_primitive_value(validator, value.Integer(123), "string")
  |> should.be_error
}

pub fn validate_date_format_test() {
  let validator = create_test_type_validator()
  
  // Valid date
  validate_primitive_value(validator, value.Date("2023-01-01"), "date")
  |> should.be_ok
  
  // Invalid date format
  validate_primitive_value(validator, value.String("not-a-date"), "date")
  |> should.be_error
}
```

### Constraint Validation Tests
```gleam
pub fn validate_cardinality_test() {
  let validator = create_test_constraint_validator()
  let element = create_element_with_cardinality(1, "3") // min: 1, max: 3
  
  // Valid cardinality (2 items)
  let values = [value.String("a"), value.String("b")]
  validate_cardinality(validator, values, element)
  |> list.length |> should.equal(0)
  
  // Invalid cardinality (0 items, min is 1)
  validate_cardinality(validator, [], element)
  |> list.length |> should.be_greater_than(0)
}

pub fn validate_fixed_value_test() {
  let validator = create_test_constraint_validator()
  let constraints = [ValueConstraint("Patient.status", FixedValue(value.String("active")))]
  
  // Valid fixed value
  validate_value_constraints(validator, value.String("active"), constraints)
  |> list.length |> should.equal(0)
  
  // Invalid fixed value
  validate_value_constraints(validator, value.String("inactive"), constraints)
  |> list.length |> should.be_greater_than(0)
}
```

### Schema Resolution Tests
```gleam
pub fn resolve_base_schema_test() {
  let resolver = create_test_schema_resolver()
  
  resolve_schema(resolver, "http://hl7.org/fhir/StructureDefinition/Patient")
  |> should.be_ok
}

pub fn resolve_profile_schema_test() {
  let resolver = create_test_schema_resolver()
  
  resolve_schema(resolver, "http://hl7.org/fhir/us/core/StructureDefinition/us-core-patient")
  |> should.be_ok
}
```

### Integration Tests
```gleam
pub fn validate_complex_profile_test() {
  let us_core_patient = load_us_core_patient_example()
  let engine = new_validation_engine_with_profiles()
  
  validate_against_profile(engine, us_core_patient, "http://hl7.org/fhir/us/core/StructureDefinition/us-core-patient")
  |> should.be_ok
  |> fn(result) { result.valid |> should.be_true }
}
```

## 📁 Files to Create
- `src/validation_engine.gleam` - Main validation engine
- `src/schema_resolver.gleam` - Schema resolution logic
- `src/type_validator.gleam` - Type validation implementation
- `src/constraint_validator.gleam` - Constraint validation
- `src/terminology_validator.gleam` - Terminology validation
- `src/reference_validator.gleam` - Reference validation
- `src/validation_context.gleam` - Validation context management
- `test/validation_engine_test.gleam` - Engine tests
- `test/type_validator_test.gleam` - Type validation tests
- `test/constraint_validator_test.gleam` - Constraint tests

## 🔗 Dependencies
- `gleam/set` for tracking visited resources
- `gleam/dict` for caching and lookups
- `gleam/string` for path manipulation
- Local types, converter, and canonical manager modules
- FHIRPath evaluator for invariant evaluation

## ✅ Success Criteria
- [ ] Basic resource validation against schemas
- [ ] Comprehensive type validation for all FHIR types
- [ ] Constraint validation including cardinality and fixed values
- [ ] Schema resolution with caching
- [ ] Terminology validation framework
- [ ] Reference validation support
- [ ] Detailed validation issue reporting
- [ ] Performance optimized for production use
- [ ] Integration with canonical manager

## 📊 Performance Goals
- Simple resource validation in < 5ms
- Complex profile validation in < 20ms
- Schema resolution cached for sub-millisecond lookup
- Memory usage scales with resource complexity
- Validation context prevents infinite recursion
- Batch validation processing for multiple resources