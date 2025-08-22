# Task 17: JSON Test Case Runner and CLI

## 🎯 Objective
Implement a comprehensive JSON test case runner that validates the FHIRPath evaluator against the official test suite, with CLI integration and coverage reporting.

## 📋 Requirements

### 1. JSON Test File Structure
Understand and parse the test case format:

```json
{
  "tests": [
    {
      "desc": "Test description",
      "expression": "Patient.name.given[0]",
      "result": ["John"],
      "inputfile": "patient-example.json"
    }
  ]
}
```

### 2. Test Runner Core
Implement comprehensive test execution:

```gleam
pub type TestCase {
  TestCase(
    description: String,
    expression: String,
    expected_result: List(Json),
    input_file: Option(String),
    should_fail: Bool
  )
}

pub type TestResult {
  Passed(description: String, expression: String)
  Failed(description: String, expression: String, expected: String, actual: String)
  Error(description: String, expression: String, error: String)
  Skipped(description: String, reason: String)
}

pub type TestSuite {
  TestSuite(
    name: String,
    tests: List(TestCase),
    results: List(TestResult)
  )
}
```

### 3. CLI Integration
Enhance the CLI with test running capabilities:

```gleam
// Enhanced CLI commands
pub type Command {
  TestRun(pattern: Option(String))      // Run tests matching pattern
  TestFile(file: String)                // Run specific test file
  TestCoverage(output: Option(String))  // Generate coverage report
  TestBench(expression: String)         // Benchmark expression
}

// Test execution functions
pub fn run_test_suite(pattern: Option(String)) -> TestSuiteResults
pub fn run_test_file(file_path: String) -> TestSuiteResults
pub fn generate_coverage_report(results: List(TestSuite)) -> CoverageReport
```

### 4. Coverage Analysis
Track which features are tested:

```gleam
pub type CoverageReport {
  CoverageReport(
    total_tests: Int,
    passed_tests: Int,
    failed_tests: Int,
    skipped_tests: Int,
    
    // Feature coverage
    operators_covered: List(String),
    functions_covered: List(String),
    types_covered: List(String),
    
    // Files processed
    test_files: List(String),
    data_files: List(String)
  )
}
```

### 5. Output Formatting
Multiple output formats for different use cases:

```gleam
// Console output
pub fn format_console_results(results: List(TestResult)) -> String
pub fn format_console_summary(suite: TestSuite) -> String

// Markdown report
pub fn generate_markdown_report(coverage: CoverageReport) -> String

// JSON report for CI/CD
pub fn generate_json_report(coverage: CoverageReport) -> Json
```

## 🧪 Testing Requirements

### Test Categories
Organize tests by functionality:

```bash
# Basic functionality
just test-eval basics literals types

# Core operations  
just test-eval navigation operators functions

# String operations
just test-eval contains starts-with length

# Mathematical operations
just test-eval plus minus multiply divide

# Collection operations
just test-eval where select all exists

# Advanced features
just test-eval polymorphics inheritance

# Generate reports
just test-coverage --output coverage-report.md
```

### Benchmark Integration
Performance testing for complex expressions:

```gleam
pub type BenchmarkResult {
  BenchmarkResult(
    expression: String,
    iterations: Int,
    total_time_ms: Float,
    avg_time_ms: Float,
    ops_per_second: Float
  )
}

pub fn benchmark_expression(expr: String, iterations: Int) -> BenchmarkResult
```

## 📁 Files to Create
- `src/test_runner.gleam` - Core test execution engine
- `src/coverage.gleam` - Coverage analysis and reporting
- `src/benchmark.gleam` - Performance benchmarking
- `src/test_format.gleam` - Output formatting utilities
- `test/test_runner_test.gleam` - Test runner validation

## 🔗 Dependencies
- `gleam/json` for test file parsing
- `gleam/regex` for pattern matching
- `file_streams` for reading test files
- `simplifile` for file system operations

## ✅ Success Criteria
- [ ] All JSON test files can be parsed and executed
- [ ] Comprehensive coverage reporting with markdown output
- [ ] CLI integration with intuitive subcommands
- [ ] Performance benchmarking for optimization
- [ ] Detailed error reporting for failed tests
- [ ] CI/CD friendly output formats

## 📊 Validation
Test against the entire `test-cases/` directory:
- 80+ JSON test files
- 1000+ individual test cases
- Coverage of all FHIRPath features
- Performance metrics for complex expressions

## 🎯 CLI Examples
```bash
# Run all tests
fhirpath test

# Run specific test file
fhirpath test test-cases/basics.json

# Run tests matching pattern
fhirpath test --pattern "string*"

# Generate coverage report
fhirpath coverage --output coverage.md

# Benchmark expression
fhirpath bench "Patient.name.where(use='official').given[0]"
```