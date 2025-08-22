# Task 19: Performance Optimization and Benchmarks

## 🎯 Objective
Implement performance optimization strategies and comprehensive benchmarking for the FHIRPath evaluator.

## 📋 Requirements

### 1. Benchmarking Framework
```gleam
pub type BenchmarkResult {
  BenchmarkResult(
    expression: String,
    data_size: String,
    iterations: Int,
    total_time_ms: Float,
    avg_time_ms: Float,
    min_time_ms: Float,
    max_time_ms: Float,
    ops_per_second: Float,
    memory_usage_mb: Float
  )
}

pub fn benchmark_expression(expr: String, data: FhirValue, iterations: Int) -> BenchmarkResult
pub fn benchmark_suite(expressions: List(String), data_sets: List(#(String, FhirValue))) -> List(BenchmarkResult)
pub fn compare_performance(baseline: BenchmarkResult, current: BenchmarkResult) -> PerformanceComparison
```

### 2. Performance Optimization
```gleam
// Lazy evaluation for collections
pub fn lazy_evaluate_collection(expressions: List(ast.Expression), context: EvaluationContext) -> LazyCollection
pub fn optimize_path_navigation(path_expr: ast.Expression) -> ast.Expression

// Caching strategies
pub fn cache_function_results(function: String, args: String, result: Collection) -> Nil
pub fn get_cached_result(function: String, args: String) -> Option(Collection)
pub fn clear_evaluation_cache() -> Nil

// Memory optimization
pub fn optimize_collection_memory(collection: Collection) -> Collection
pub fn stream_large_collections(collection: Collection, chunk_size: Int) -> Iterator(Collection)
```

### 3. Performance Profiling
```gleam
pub type ProfileResult {
  ProfileResult(
    expression: String,
    evaluation_steps: List(EvaluationStep),
    bottlenecks: List(Bottleneck),
    memory_allocations: Int,
    gc_collections: Int
  )
}

pub fn profile_evaluation(expr: ast.Expression, context: EvaluationContext) -> ProfileResult
pub fn identify_bottlenecks(profile: ProfileResult) -> List(OptimizationSuggestion)
```

### 4. Scalability Testing
```gleam
pub fn test_with_large_datasets(expressions: List(String), sizes: List(Int)) -> List(BenchmarkResult)
pub fn test_memory_scalability(max_collection_size: Int) -> MemoryScalabilityReport
pub fn test_concurrent_evaluation(expression: String, threads: Int) -> ConcurrencyReport
```

## 🧪 Testing Requirements

### Basic Benchmarking
```gleam
// Simple expression benchmarking
let result = benchmark_expression("Patient.name.given[0]", patient_data, 1000)
assert result.avg_time_ms < 5.0 // Should be under 5ms average
assert result.ops_per_second > 200.0

// Complex expression benchmarking  
let complex_expr = "Patient.name.where(use='official').given.where($this.startsWith('J'))"
let complex_result = benchmark_expression(complex_expr, large_patient_data, 100)
assert complex_result.avg_time_ms < 50.0 // Should be under 50ms for complex expressions
```

### Performance Regression Tests
```gleam
// Ensure new changes don't degrade performance
let baseline = load_baseline_benchmarks()
let current = run_current_benchmarks()
let comparison = compare_performance(baseline.get("basic_navigation"), current.get("basic_navigation"))
assert comparison.performance_change < 0.1 // Less than 10% degradation allowed
```

### Memory Usage Tests
```gleam
// Memory usage should be reasonable
let memory_test = benchmark_expression("Patient.name.repeat(1000)", patient_data, 10)
assert memory_test.memory_usage_mb < 100.0 // Should not use more than 100MB

// Memory should be released after evaluation
let before_memory = get_memory_usage()
let _ = evaluate_large_collection(huge_dataset)
force_gc()
let after_memory = get_memory_usage()
assert after_memory - before_memory < 50.0 // Memory should be mostly released
```

### Scalability Tests
```gleam
// Performance should scale reasonably with data size
let small_result = benchmark_expression("Patient.name", small_bundle, 100)
let large_result = benchmark_expression("Patient.name", large_bundle, 100)
let scale_factor = large_result.avg_time_ms / small_result.avg_time_ms
assert scale_factor < 10.0 // Should not be more than 10x slower for 100x data
```

## 📁 Files to Create
- `src/benchmark.gleam` - Benchmarking framework
- `src/performance.gleam` - Performance optimization utilities
- `src/profiling.gleam` - Performance profiling tools
- `src/caching.gleam` - Result caching system
- `test/performance_test.gleam` - Performance tests
- `benchmarks/` - Benchmark test suites and data

## 🔗 Dependencies
- High-resolution timing utilities
- Memory usage monitoring
- Statistical analysis for benchmark results
- Caching data structures

## ✅ Success Criteria
- [ ] Comprehensive benchmarking framework
- [ ] Performance baselines established
- [ ] Memory usage optimized for large datasets
- [ ] Caching improves repeated evaluations
- [ ] Scalability tested up to realistic limits
- [ ] Regression detection in CI/CD pipeline

## 📊 Performance Targets

### Response Time Targets
- **Simple expressions** (e.g., `Patient.name`): < 1ms average
- **Path navigation** (e.g., `Patient.name.given[0]`): < 5ms average  
- **Function calls** (e.g., `name.where(use='official')`): < 10ms average
- **Complex expressions** (multiple functions/operators): < 50ms average

### Memory Targets
- **Small collections** (< 100 items): < 10MB peak usage
- **Medium collections** (< 1,000 items): < 50MB peak usage
- **Large collections** (< 10,000 items): < 200MB peak usage
- **Memory cleanup**: > 90% memory released after evaluation

### Scalability Targets
- **Linear scaling**: Performance should scale linearly with data size
- **Concurrent evaluation**: Support multiple concurrent evaluations
- **Large datasets**: Handle FHIR bundles with 10,000+ resources

## 🎯 Optimization Strategies
- **Lazy evaluation**: Only evaluate what's needed
- **Path optimization**: Combine multiple path steps
- **Result caching**: Cache expensive function results
- **Memory pooling**: Reuse collection objects
- **Streaming**: Process large collections in chunks