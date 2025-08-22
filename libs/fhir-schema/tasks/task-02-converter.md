# Task 02: StructureDefinition to FHIRSchema Converter

## 🎯 Objective
Implement the conversion engine that transforms FHIR StructureDefinitions into optimized FHIRSchema format.

## 📋 Requirements

### 1. Converter Core
```gleam
pub type FhirSchemaConverter {
  FhirSchemaConverter(
    context: ConversionContext,
    element_processor: ElementProcessor,
    constraint_processor: ConstraintProcessor,
    type_resolver: TypeResolver,
  )
}

pub type ConversionContext {
  ConversionContext(
    base_definitions: Dict(String, FhirSchema),
    type_cache: Dict(String, List(ElementType)),
    conversion_stats: ConversionStats,
  )
}

pub type ConversionResult {
  ConversionResult(
    schema: FhirSchema,
    warnings: List(ConversionWarning),
    stats: ConversionStats,
  )
}

pub fn new_converter() -> FhirSchemaConverter
pub fn convert(converter: FhirSchemaConverter, structure_def: StructureDefinition) -> Result(ConversionResult, ConversionError)
pub fn convert_batch(converter: FhirSchemaConverter, structure_defs: List(StructureDefinition)) -> Result(List(ConversionResult), ConversionError)
```

### 2. Element Processing
```gleam
pub type ElementProcessor {
  ElementProcessor(
    type_mapper: TypeMapper,
    constraint_extractor: ConstraintExtractor,
    slicing_processor: SlicingProcessor,
  )
}

pub fn process_element_definition(processor: ElementProcessor, element_def: ElementDefinition, context: ConversionContext) -> Result(SchemaElement, ProcessingError)
pub fn merge_differential_elements(base_elements: List(ElementDefinition), differential: List(ElementDefinition)) -> Result(List(ElementDefinition), MergeError)
pub fn extract_element_constraints(element_def: ElementDefinition) -> List(ElementConstraint)
```

### 3. Type Resolution
```gleam
pub type TypeResolver {
  TypeResolver(
    primitive_types: Dict(String, TypeDefinition),
    complex_types: Dict(String, TypeDefinition),
    profile_cache: Dict(String, ProfileInfo),
  )
}

pub type TypeDefinition {
  TypeDefinition(
    name: String,
    base_type: Option(String),
    properties: Dict(String, PropertyDefinition),
  )
}

pub fn resolve_element_types(resolver: TypeResolver, type_refs: List(TypeRef)) -> Result(List(ElementType), TypeResolutionError)
pub fn resolve_profile_constraints(resolver: TypeResolver, profile_url: String) -> Result(List(SchemaConstraint), TypeResolutionError)
```

### 4. Constraint Processing
```gleam
pub type ConstraintProcessor {
  ConstraintProcessor(
    invariant_parser: InvariantParser,
    binding_processor: BindingProcessor,
    slicing_analyzer: SlicingAnalyzer,
  )
}

pub fn process_element_constraints(processor: ConstraintProcessor, element_def: ElementDefinition) -> Result(List(SchemaConstraint), ConstraintError)
pub fn convert_fhirpath_invariant(expression: String, description: String) -> Result(SchemaConstraint, InvariantError)
pub fn process_terminology_binding(binding: ElementBinding) -> Result(TerminologyBinding, BindingError)
```

### 5. Slicing Support
```gleam
pub type SlicingDefinition {
  SlicingDefinition(
    discriminator: List(SlicingDiscriminator),
    description: Option(String),
    ordered: Bool,
    rules: SlicingRules,
  )
}

pub type SlicingDiscriminator {
  SlicingDiscriminator(
    type_: String, // "value" | "pattern" | "type" | "profile" | "exists"
    path: String,
  )
}

pub type SlicingRules {
  Open
  Closed
  OpenAtEnd
}

pub fn process_slicing(element_def: ElementDefinition, related_elements: List(ElementDefinition)) -> Result(Option(SlicingDefinition), SlicingError)
```

### 6. Choice Type Handling
```gleam
pub type ChoiceTypeHandler {
  ChoiceTypeHandler(
    type_analyzer: ChoiceTypeAnalyzer,
    constraint_generator: ChoiceConstraintGenerator,
  )
}

pub fn process_choice_type(handler: ChoiceTypeHandler, element_path: String, type_choices: List(TypeRef)) -> Result(List(SchemaElement), ChoiceTypeError)
pub fn generate_choice_constraints(choices: List(ElementType)) -> List(SchemaConstraint)
```

## 🧪 Testing Requirements

### Basic Conversion Tests
```gleam
pub fn convert_simple_structure_definition_test() {
  let structure_def = create_simple_patient_structure_def()
  let converter = new_converter()
  
  let result = convert(converter, structure_def)
  result |> should.be_ok
  
  case result {
    Ok(conversion_result) -> {
      conversion_result.schema.name |> should.equal("Patient")
      conversion_result.schema.url |> should.equal("http://hl7.org/fhir/StructureDefinition/Patient")
    }
    Error(_) -> should.fail()
  }
}

pub fn convert_with_constraints_test() {
  let structure_def = create_structure_def_with_constraints()
  let converter = new_converter()
  
  let result = convert(converter, structure_def)
  result |> should.be_ok
  
  case result {
    Ok(conversion_result) -> {
      list.length(conversion_result.schema.constraints) |> should.be_greater_than(0)
    }
    Error(_) -> should.fail()
  }
}
```

### Element Processing Tests
```gleam
pub fn process_element_definition_test() {
  let element_def = ElementDefinition(
    id: "Patient.active",
    path: "Patient.active",
    min: 0,
    max: "1",
    types: [TypeRef("boolean", option.None, option.None)],
    binding: option.None,
    constraints: [],
    fixed: option.None,
    pattern: option.None,
  )
  
  let processor = create_test_element_processor()
  let context = create_test_context()
  
  process_element_definition(processor, element_def, context)
  |> should.be_ok
}
```

### Type Resolution Tests
```gleam
pub fn resolve_primitive_type_test() {
  let resolver = create_test_type_resolver()
  let type_refs = [TypeRef("string", option.None, option.None)]
  
  resolve_element_types(resolver, type_refs)
  |> should.be_ok
  |> list.length
  |> should.equal(1)
}

pub fn resolve_complex_type_test() {
  let resolver = create_test_type_resolver()
  let type_refs = [TypeRef("HumanName", option.None, option.None)]
  
  resolve_element_types(resolver, type_refs)
  |> should.be_ok
}
```

### Batch Conversion Tests
```gleam
pub fn convert_batch_test() {
  let structure_defs = [
    create_patient_structure_def(),
    create_observation_structure_def(),
    create_practitioner_structure_def(),
  ]
  let converter = new_converter()
  
  convert_batch(converter, structure_defs)
  |> should.be_ok
  |> list.length
  |> should.equal(3)
}
```

## 📁 Files to Create
- `src/converter.gleam` - Main conversion engine
- `src/element_processor.gleam` - Element definition processing
- `src/type_resolver.gleam` - Type resolution and mapping
- `src/constraint_processor.gleam` - Constraint extraction and conversion
- `src/slicing.gleam` - Slicing support
- `src/choice_types.gleam` - Choice type handling
- `test/converter_test.gleam` - Conversion tests
- `test/element_processor_test.gleam` - Element processing tests
- `test/type_resolver_test.gleam` - Type resolution tests

## 🔗 Dependencies
- `gleam/dict` for caching and lookups
- `gleam/list` for element processing
- `gleam/result` for error handling
- `gleam/string` for path manipulation
- Local types and validation modules

## ✅ Success Criteria
- [ ] Basic StructureDefinition conversion working
- [ ] Element definition processing complete
- [ ] Type resolution for primitives and complex types
- [ ] Constraint extraction and conversion
- [ ] Slicing support for complex profiles
- [ ] Choice type handling
- [ ] Batch conversion with parallel processing
- [ ] Comprehensive error handling and warnings
- [ ] Performance optimized for large schemas

## 📊 Performance Goals
- Convert simple schemas in < 1ms
- Convert complex schemas (100+ elements) in < 10ms
- Batch conversion of 10 schemas in < 50ms
- Memory usage scales linearly with schema complexity
- Type resolution cache improves repeated conversions by 80%