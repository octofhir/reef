# FHIRPath Gleam Library Ecosystem

This directory contains Gleam implementations of the core FHIR libraries needed for comprehensive FHIR processing and validation. These libraries are designed to be easily extracted into separate repositories when the project matures.

## Libraries

### 1. [Canonical Manager](./canonical-manager/) 
A Gleam implementation analog of the Rust `octofhir-canonical-manager` library for managing FHIR Implementation Guide packages, providing fast canonical URL resolution and resource search capabilities.

**Core Features:**
- Package Management: Install, update, and remove FHIR packages
- Fast Canonical URL Resolution with indexing
- Advanced Resource Search capabilities
- Search Parameter Retrieval
- Registry Support for standard FHIR package registries

### 2. [FHIR Schema](./fhir-schema/)
A Gleam implementation analog of the Rust `octofhir-fhirschema` library for converting FHIR StructureDefinitions to FHIRSchema and validating FHIR resources.

**Core Features:**
- Convert StructureDefinitions to FHIRSchema format
- Schema validation engine for FHIR resources
- Package management integration
- High-performance parallel processing
- Hierarchical caching with compression

## Design Principles

### Modularity
Each library is designed as a self-contained module that can be easily extracted into a separate Gleam project when needed.

### API Consistency
All libraries follow consistent Gleam patterns and integrate seamlessly with the FHIRPath evaluator.

### Performance
Implementations focus on efficient memory usage and fast processing suitable for production FHIR systems.

### Future Migration
The code structure is designed to facilitate easy migration to separate repositories:
- No circular dependencies between libraries
- Clear module boundaries
- Self-contained test suites
- Independent configuration systems

## Development Structure

```
libs/
├── canonical-manager/          # Canonical URL resolution and package management
│   ├── src/
│   ├── test/
│   ├── tasks/
│   └── README.md
├── fhir-schema/               # FHIRSchema conversion and validation
│   ├── src/
│   ├── test/
│   ├── tasks/
│   └── README.md
└── README.md                  # This file
```

## Integration with FHIRPath

These libraries are designed to complement the FHIRPath evaluator by providing:
- **Type Checking**: FHIRSchema validation for proper FHIR resource validation
- **Resource Resolution**: Canonical URL resolution for resource references
- **Package Management**: Install and manage FHIR Implementation Guides
- **Search Capabilities**: Advanced querying of FHIR resources and definitions

## Next Steps

1. Implement Canonical Manager tasks (see `./canonical-manager/tasks/`)
2. Implement FHIR Schema tasks (see `./fhir-schema/tasks/`)
3. Integrate both libraries with the FHIRPath evaluator
4. Create migration documentation for separate repository extraction