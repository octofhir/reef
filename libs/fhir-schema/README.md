# FHIR Schema - Gleam Implementation

A Gleam implementation of FHIR StructureDefinition to FHIRSchema conversion and validation capabilities, analogous to the Rust `octofhir-fhirschema` library.

## Overview

This library provides high-performance conversion from FHIR StructureDefinitions to FHIRSchema format and validates FHIR resources against those schemas. It's designed to provide type checking and validation capabilities for FHIR processing systems.

## Core Features

### StructureDefinition Conversion
- Convert FHIR StructureDefinitions to FHIRSchema format
- Handle complex constraints and slicing
- Support for choice types and polymorphism
- Parallel batch processing for multiple definitions
- Element extraction from snapshot/differential

### Schema Validation
- Validate FHIR resources against FHIRSchema definitions
- Comprehensive constraint checking
- Detailed validation error reporting
- Support for custom validation rules
- Performance-optimized validation engine

### Package Integration
- Integration with canonical manager for package-based schemas
- Automatic schema discovery and loading
- Dependency resolution for schema references
- Version management for schema evolution

### Storage and Caching
- Hierarchical caching system with compression
- Efficient memory usage with LRU strategies
- Persistent storage for compiled schemas
- Fast schema lookup and retrieval

## API Design

The library follows Gleam conventions and integrates with the canonical manager:

```gleam
// Basic conversion
let converter = fhir_schema.new_converter()
let schema = fhir_schema.convert_structure_definition(converter, structure_def)

// Validation
let validator = fhir_schema.new_validator()
let issues = fhir_schema.validate_resource(validator, resource, schema)

// Package-based operations
let package_manager = fhir_schema.new_package_manager(config)
let schemas = fhir_schema.load_package_schemas(package_manager, "hl7.fhir.us.core")

// Batch processing
let batch_results = fhir_schema.convert_batch(converter, structure_definitions)
```

## Implementation Tasks

See the `tasks/` directory for detailed implementation tasks:

1. **Foundation** - Core types, schema definitions, and error handling
2. **Converter** - StructureDefinition to FHIRSchema conversion
3. **Validation** - Resource validation against schemas
4. **Constraints** - Complex constraint handling and slicing
5. **Storage** - Hierarchical caching and persistent storage
6. **Package Management** - Integration with canonical manager
7. **Performance** - Optimization and parallel processing

## Architecture

The library is structured in modules:

- `types` - Core FHIRSchema types and definitions
- `converter` - StructureDefinition conversion logic
- `validation` - Resource validation engine
- `constraints` - Constraint processing and evaluation
- `storage` - Caching and persistent storage
- `package` - Package management integration
- `error` - Error types and handling

## FHIRSchema Format

FHIRSchema is a simplified, validation-optimized representation of FHIR StructureDefinitions:

```gleam
pub type FhirSchema {
  FhirSchema(
    url: String,
    name: String,
    base_definition: Option(String),
    elements: Dict(String, SchemaElement),
    constraints: List(SchemaConstraint),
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
  )
}
```

## Validation Engine

The validation engine provides:

- **Structure Validation**: Ensures resources match schema structure
- **Cardinality Checking**: Validates min/max element occurrences
- **Type Validation**: Ensures values match expected types
- **Constraint Evaluation**: Processes complex business rules
- **Reference Validation**: Validates resource references
- **Terminology Validation**: Checks code/coding values

## Performance Characteristics

Based on the Rust implementation:

- Convert 7 complex schemas in ~10ms
- Maximum 77MB memory usage for large schema sets
- LRU caching reducing memory footprint by 70%
- 100% compatibility with reference TypeScript implementation

## Migration Strategy

This library is designed to be easily extracted into a separate repository:

- Self-contained schema processing logic
- No dependencies on FHIRPath evaluation
- Independent validation engine
- Separate test suite with golden tests
- Clear integration points

When ready, this can become `gleam_fhir_schema` or similar package.

## Integration Points

- **FHIRPath Evaluator**: Provides type checking for expressions
- **Canonical Manager**: Resolves schema references and manages packages
- **Resource Processing**: Validates FHIR resources before processing
- **Package Systems**: Manages schema versioning and dependencies