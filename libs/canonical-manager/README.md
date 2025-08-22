# Canonical Manager - Gleam Implementation

A Gleam implementation of FHIR canonical URL resolution and package management capabilities, analogous to the Rust `octofhir-canonical-manager` library.

## Overview

This library provides fast canonical URL resolution and resource search capabilities for FHIR Implementation Guide packages. It's designed to be a foundational component for FHIR processing systems that need to resolve canonical URLs and manage FHIR packages.

## Core Features

### Package Management
- Install FHIR packages from standard registries
- Update and remove installed packages
- Dependency resolution and validation
- Package metadata management

### Canonical URL Resolution
- Fast lookup of resources by canonical URL
- Indexing for optimal performance
- Support for versioned canonical URLs
- Automatic fallback resolution strategies

### Resource Search
- Query FHIR resources by type and package
- Advanced filtering and search criteria
- Search parameter retrieval by resource type
- Full-text search capabilities

### Registry Integration
- Compatible with standard FHIR package registries
- Authentication and authorization support
- Package discovery and browsing
- Automatic package updates

## API Design

The library follows Gleam conventions and provides a clean, functional API:

```gleam
// Basic usage
let manager = canonical_manager.new(config)
let result = canonical_manager.install_package(manager, "hl7.fhir.us.core", "6.1.0")
let resource = canonical_manager.resolve(manager, "http://hl7.org/fhir/us/core/StructureDefinition/us-core-patient")

// Search functionality
let search_results = canonical_manager.search(manager)
  |> search.resource_type("StructureDefinition")
  |> search.package("hl7.fhir.us.core")
  |> search.execute()

// Search parameters
let search_params = canonical_manager.get_search_parameters(manager, "Patient")
```

## Implementation Tasks

See the `tasks/` directory for detailed implementation tasks:

1. **Foundation** - Core types, configuration, and error handling
2. **Storage** - Binary storage with compression and caching
3. **Registry** - Package registry integration and authentication
4. **Resolution** - Canonical URL resolution with indexing
5. **Search** - Advanced resource search capabilities
6. **Package Management** - Install, update, remove packages
7. **CLI Integration** - Command-line interface support

## Architecture

The library is structured in modules:

- `config` - Configuration management
- `storage` - Persistent storage with caching
- `registry` - Package registry integration
- `resolver` - Canonical URL resolution
- `search` - Resource search functionality
- `package` - Package management operations
- `error` - Error types and handling

## Migration Strategy

This library is designed to be easily extracted into a separate repository:

- No dependencies on FHIRPath-specific code
- Self-contained module structure
- Independent test suite
- Separate configuration system
- Clear API boundaries

When ready, this can become `gleam_canonical_manager` or similar package.

## Performance Goals

- Sub-millisecond canonical URL resolution
- Efficient memory usage with LRU caching
- Parallel package processing
- Minimal startup time for resolution queries
- Optimal storage format with compression