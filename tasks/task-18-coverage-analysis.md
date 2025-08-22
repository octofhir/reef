# Task 18: Test Coverage Analysis and Reporting

## 🎯 Objective
Implement comprehensive test coverage analysis, reporting, and CI/CD integration for the FHIRPath evaluator.

## 📋 Requirements

### 1. Coverage Analysis Engine
```gleam
pub type CoverageReport {
  CoverageReport(
    // Overall metrics
    total_tests: Int,
    passed_tests: Int,
    failed_tests: Int,
    skipped_tests: Int,
    coverage_percentage: Float,
    
    // Feature coverage
    functions_tested: Dict(String, FunctionCoverage),
    operators_tested: Dict(String, OperatorCoverage),
    types_tested: List(String),
    
    // File analysis
    test_files_processed: List(String),
    data_files_used: List(String),
    
    // Performance metrics
    total_execution_time: Float,
    average_test_time: Float,
    slowest_tests: List(#(String, Float))
  )
}

pub type FunctionCoverage {
  FunctionCoverage(
    name: String,
    tests_count: Int,
    edge_cases_tested: Int,
    error_cases_tested: Int,
    performance_tested: Bool
  )
}
```

### 2. Report Generation
```gleam
pub fn generate_markdown_report(coverage: CoverageReport) -> String
pub fn generate_html_report(coverage: CoverageReport) -> String  
pub fn generate_json_report(coverage: CoverageReport) -> String
pub fn generate_console_summary(coverage: CoverageReport) -> String
```

### 3. Coverage Tracking
```gleam
pub fn track_function_usage(function_name: String, test_name: String, coverage: CoverageReport) -> CoverageReport
pub fn track_operator_usage(operator: String, test_name: String, coverage: CoverageReport) -> CoverageReport
pub fn track_type_usage(type_name: String, test_name: String, coverage: CoverageReport) -> CoverageReport
pub fn analyze_test_complexity(expression: String) -> ComplexityMetrics
```

### 4. Gap Analysis
```gleam
pub fn identify_untested_functions(coverage: CoverageReport, available_functions: List(String)) -> List(String)
pub fn identify_missing_edge_cases(coverage: CoverageReport) -> List(String)
pub fn suggest_additional_tests(coverage: CoverageReport) -> List(TestSuggestion)
```

## 🧪 Testing Requirements

### Coverage Calculation Tests
```gleam
// Function coverage calculation
let coverage = CoverageReport(...)
let updated = track_function_usage("where", "test-where-basic", coverage)
assert updated.functions_tested.get("where").tests_count > coverage.functions_tested.get("where").tests_count

// Overall percentage calculation
let metrics = calculate_coverage_percentage(test_results)
assert metrics >= 0.0 && metrics <= 100.0
```

### Report Generation Tests
```gleam
// Markdown report generation
let report = generate_markdown_report(sample_coverage)
assert string.contains(report, "# FHIRPath Test Coverage Report")
assert string.contains(report, "## Function Coverage")

// JSON report for CI/CD
let json_report = generate_json_report(sample_coverage)
let parsed = json.decode(json_report, coverage_decoder)
assert result.is_ok(parsed)
```

### Gap Analysis Tests
```gleam
// Missing function identification
let available = ["where", "select", "exists", "count"]
let untested = identify_untested_functions(partial_coverage, available)
assert list.contains(untested, "exists")

// Test suggestions
let suggestions = suggest_additional_tests(coverage_with_gaps)
assert list.length(suggestions) > 0
```

## 📁 Files to Create
- `src/coverage.gleam` - Coverage analysis engine
- `src/reports.gleam` - Report generation utilities
- `src/gap_analysis.gleam` - Coverage gap identification
- `templates/coverage_report.html` - HTML report template
- `templates/coverage_report.md` - Markdown report template  
- `test/coverage_test.gleam` - Coverage analysis tests

## 🔗 Dependencies
- `gleam/json` for JSON report generation
- `gleam/regex` for pattern analysis
- Template engine for report formatting
- File I/O utilities for report output

## ✅ Success Criteria
- [ ] Accurate coverage percentage calculation
- [ ] Detailed function and operator coverage tracking
- [ ] Multiple report output formats
- [ ] Gap analysis and test suggestions
- [ ] Performance metrics collection
- [ ] CI/CD integration support

## 📊 Output Formats

### Console Summary
```
FHIRPath Test Coverage Summary
=============================
Total Tests: 1,247
Passed: 1,201 (96.3%)
Failed: 32 (2.6%) 
Skipped: 14 (1.1%)

Function Coverage: 58/64 functions (90.6%)
Operator Coverage: 23/25 operators (92.0%)
Type Coverage: 15/18 types (83.3%)

Top Missing Coverage:
- resolve() function: 0 tests
- extension() function: 2 tests (needs edge cases)
- polymorphic types: limited testing
```

### Markdown Report
```markdown
# FHIRPath Test Coverage Report

## Executive Summary
- **Total Coverage**: 91.2%
- **Functions Tested**: 58/64 (90.6%)
- **All Tests Pass Rate**: 96.3%

## Function Coverage Details
| Function | Tests | Edge Cases | Performance |
|----------|--------|------------|-------------|
| where()  | 15     | ✅ 8       | ✅ Yes      |
| select() | 12     | ✅ 6       | ✅ Yes      |
| count()  | 8      | ⚠️ 3       | ❌ No       |
```

## 🎯 Integration Points
- **CI/CD pipelines**: JSON reports for automated analysis
- **Development workflow**: Console summaries for quick feedback  
- **Documentation**: HTML reports for comprehensive review
- **Quality gates**: Coverage thresholds for deployment