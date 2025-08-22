# FHIRPath Evaluator Implementation Plan

## 🎯 Project Overview

Implement a complete FHIRPath evaluator that executes parsed AST against FHIR data, following the official FHIRPath specification. The evaluator will be validated against the comprehensive test suite in `test-cases/`.

## 🏗️ Core Architecture

### 1. **Evaluation Model**
- **Collection-Centric**: All expressions return collections (even single values)
- **Type System**: Support for all FHIR data types with proper conversion
- **Context Management**: Variable scoping and `$this`/`$index` handling
- **Path Navigation**: Hierarchical traversal of FHIR resources

### 2. **Key Components**
```
src/
├── evaluator.gleam          # Main evaluation engine
├── value.gleam             # Value types and collection handling
├── context.gleam           # Evaluation context and variables
├── functions/              # Built-in function implementations
│   ├── collections.gleam   # Collection functions (where, select, etc.)
│   ├── existence.gleam     # exists, empty, etc.
│   ├── math.gleam          # Mathematical functions
│   ├── string.gleam        # String manipulation
│   ├── datetime.gleam      # Date/time functions
│   └── types.gleam         # Type checking and conversion
├── operators.gleam         # Binary/unary operator evaluation
├── navigation.gleam        # Path traversal logic
└── test_runner.gleam       # JSON test case executor
```

## 📋 Implementation Tasks

### Phase 1: Foundation (Tasks 01-03)
- **Task 01**: Core value system and collection handling
- **Task 02**: Evaluation context and variable management  
- **Task 03**: Basic evaluator structure and AST traversal

### Phase 2: Core Operations (Tasks 04-08)
- **Task 04**: Path navigation and property access
- **Task 05**: Binary operators (arithmetic, comparison, logical)
- **Task 06**: Unary operators and parentheses
- **Task 07**: Literal evaluation and type handling
- **Task 08**: Index and collection operations

### Phase 3: Function Library (Tasks 09-13)
- **Task 09**: Collection functions (where, select, all, exists)
- **Task 10**: String functions (contains, startsWith, length, etc.)
- **Task 11**: Mathematical functions (abs, ceiling, floor, etc.)
- **Task 12**: Date/time functions (now, today, etc.)
- **Task 13**: Type functions (is, as, convertsTo, etc.)

### Phase 4: Advanced Features (Tasks 14-16)  
- **Task 14**: Function calls and method chaining
- **Task 15**: Complex type handling and polymorphism
- **Task 16**: Error handling and edge cases

### Phase 5: Testing & Validation (Tasks 17-20)
- **Task 17**: JSON test case runner and CLI
- **Task 18**: Test coverage analysis and reporting
- **Task 19**: Performance optimization and benchmarks
- **Task 20**: Documentation and examples

## 🧪 Validation Strategy

### Test Suite Integration
- **100+ JSON test files** covering all FHIRPath features
- **Input/Output validation** against expected results
- **Coverage analysis** to ensure comprehensive testing
- **CLI interface** for running specific test categories

### Test Categories
```bash
# Basic functionality
just test-eval basics literals types

# Core operations  
just test-eval navigation operators functions

# Advanced features
just test-eval polymorphics inheritance complex

# Generate coverage report
just test-coverage
```

## 📊 Success Metrics

- **✅ All JSON test cases passing**
- **✅ 100% FHIRPath function coverage**
- **✅ Proper error handling for edge cases**
- **✅ Performance benchmarks for complex expressions**
- **✅ Complete documentation with examples**

## 🔧 Technical Requirements

### FHIRPath Specification Compliance
1. **Collection Semantics**: Ordered, non-unique, 0-based indexing
2. **Type System**: All FHIR primitive and complex types
3. **Function Library**: 60+ built-in functions
4. **Operator Precedence**: Mathematically correct evaluation
5. **Context Management**: Variable scoping and iteration contexts

### Integration Points
- **Parser Integration**: Seamless AST evaluation
- **FHIR Data**: JSON resource processing
- **Error Reporting**: Detailed diagnostic messages
- **CLI Interface**: Interactive testing and validation

---

**This plan provides a systematic approach to implementing a production-ready FHIRPath evaluator with comprehensive testing and validation.**