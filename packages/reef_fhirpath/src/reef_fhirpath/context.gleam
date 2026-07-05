import gleam/dict.{type Dict}
import gleam/option.{type Option}
import reef_fhirpath/error.{type EvaluationError}
import reef_fhirpath/model.{type ModelProvider}
import reef_fhirpath/value.{type Collection, type FhirValue}

/// Function type for FHIRPath built-in functions
pub type Function =
  fn(List(FhirValue), EvaluationContext) -> Result(Collection, EvaluationError)

/// Evaluation context for FHIRPath expression evaluation
pub type EvaluationContext {
  EvaluationContext(
    // Current focus/root data
    root: FhirValue,
    current: FhirValue,
    // Variable bindings
    variables: Dict(String, FhirValue),
    // Iteration context for loops and filters
    this_binding: Option(FhirValue),
    index_binding: Option(Int),
    // Accumulator for aggregate()
    total_binding: Option(FhirValue),
    // Function resolution
    functions: Dict(String, Function),
    // FHIR model for type-aware navigation (default: empty / no FHIR knowledge)
    model: ModelProvider,
    // Debugging/tracing
    trace_enabled: Bool,
    call_stack: List(String),
  )
}

// Context creation

/// Create a new evaluation context with the given root value
pub fn new_context(root: FhirValue) -> EvaluationContext {
  EvaluationContext(
    root: root,
    current: root,
    variables: dict.new(),
    this_binding: option.None,
    index_binding: option.None,
    total_binding: option.None,
    functions: dict.new(),
    model: model.empty(),
    trace_enabled: False,
    call_stack: [],
  )
}

/// Create a context with a different current value
pub fn with_current(
  context: EvaluationContext,
  current: FhirValue,
) -> EvaluationContext {
  EvaluationContext(..context, current: current)
}

/// Create a context with tracing enabled
pub fn with_tracing(
  context: EvaluationContext,
  enabled: Bool,
) -> EvaluationContext {
  EvaluationContext(..context, trace_enabled: enabled)
}

/// Inject a FHIR model provider for type-aware evaluation.
pub fn with_model(
  context: EvaluationContext,
  provider: ModelProvider,
) -> EvaluationContext {
  EvaluationContext(..context, model: provider)
}

/// The context's model provider.
pub fn get_model(context: EvaluationContext) -> ModelProvider {
  context.model
}

// Variable management

/// Define a variable in the context
pub fn define_variable(
  context: EvaluationContext,
  name: String,
  value: FhirValue,
) -> EvaluationContext {
  EvaluationContext(
    ..context,
    variables: dict.insert(context.variables, name, value),
  )
}

/// Get a variable value from the context
pub fn get_variable(
  context: EvaluationContext,
  name: String,
) -> Result(FhirValue, EvaluationError) {
  case dict.get(context.variables, name) {
    Ok(value) -> Ok(value)
    Error(_) -> Error(error.unknown_variable(name))
  }
}

/// Check if a variable exists in the context
pub fn has_variable(context: EvaluationContext, name: String) -> Bool {
  dict.has_key(context.variables, name)
}

/// Remove a variable from the context
pub fn undefine_variable(
  context: EvaluationContext,
  name: String,
) -> EvaluationContext {
  EvaluationContext(..context, variables: dict.delete(context.variables, name))
}

// Iteration context

/// Create a context with iteration bindings ($this and $index)
pub fn with_iteration(
  context: EvaluationContext,
  this: FhirValue,
  index: Int,
) -> EvaluationContext {
  EvaluationContext(
    ..context,
    this_binding: option.Some(this),
    index_binding: option.Some(index),
  )
}

/// Get the current $this binding
pub fn get_this(context: EvaluationContext) -> Option(FhirValue) {
  context.this_binding
}

/// Get the current $index binding
pub fn get_index(context: EvaluationContext) -> Option(Int) {
  context.index_binding
}

/// Bind the aggregate() accumulator ($total)
pub fn with_total(
  context: EvaluationContext,
  total: Option(FhirValue),
) -> EvaluationContext {
  EvaluationContext(..context, total_binding: total)
}

/// Get the current $total binding
pub fn get_total(context: EvaluationContext) -> Option(FhirValue) {
  context.total_binding
}

/// Clear iteration bindings
pub fn clear_iteration(context: EvaluationContext) -> EvaluationContext {
  EvaluationContext(
    ..context,
    this_binding: option.None,
    index_binding: option.None,
  )
}

// Function management

/// Register a function in the context
pub fn register_function(
  context: EvaluationContext,
  name: String,
  func: Function,
) -> EvaluationContext {
  EvaluationContext(
    ..context,
    functions: dict.insert(context.functions, name, func),
  )
}

/// Resolve a function by name
pub fn resolve_function(
  context: EvaluationContext,
  name: String,
) -> Result(Function, EvaluationError) {
  case dict.get(context.functions, name) {
    Ok(func) -> Ok(func)
    Error(_) -> Error(error.unknown_function(name))
  }
}

/// Check if a function is registered
pub fn has_function(context: EvaluationContext, name: String) -> Bool {
  dict.has_key(context.functions, name)
}

/// Get all registered function names
pub fn get_function_names(context: EvaluationContext) -> List(String) {
  dict.keys(context.functions)
}

// Call stack management

/// Push a function call onto the call stack
pub fn push_call(
  context: EvaluationContext,
  function_name: String,
) -> EvaluationContext {
  EvaluationContext(..context, call_stack: [function_name, ..context.call_stack])
}

/// Pop a function call from the call stack
pub fn pop_call(context: EvaluationContext) -> EvaluationContext {
  case context.call_stack {
    [] -> context
    [_, ..rest] -> EvaluationContext(..context, call_stack: rest)
  }
}

/// Get the current call stack
pub fn get_call_stack(context: EvaluationContext) -> List(String) {
  context.call_stack
}

// Context queries

/// Get the root value
pub fn get_root(context: EvaluationContext) -> FhirValue {
  context.root
}

/// Get the current focus value
pub fn get_current(context: EvaluationContext) -> FhirValue {
  context.current
}

/// Check if tracing is enabled
pub fn is_tracing_enabled(context: EvaluationContext) -> Bool {
  context.trace_enabled
}

/// Get all variable names
pub fn get_variable_names(context: EvaluationContext) -> List(String) {
  dict.keys(context.variables)
}

// Standard function registration

/// Register common FHIRPath functions (placeholder implementations)
pub fn with_standard_functions(
  context: EvaluationContext,
) -> EvaluationContext {
  context
  |> register_function("empty", fn(_, _) { Ok([]) })
  |> register_function("exists", placeholder_function("exists"))
  |> register_function("where", placeholder_function("where"))
  |> register_function("select", placeholder_function("select"))
  |> register_function("first", placeholder_function("first"))
  |> register_function("last", placeholder_function("last"))
  |> register_function("count", placeholder_function("count"))
  |> register_function("length", placeholder_function("length"))
  |> register_function("contains", placeholder_function("contains"))
}

// Helper function for placeholder implementations
fn placeholder_function(name: String) -> Function {
  fn(_args: List(FhirValue), _context: EvaluationContext) -> Result(
    Collection,
    EvaluationError,
  ) {
    Error(error.runtime_error(
      "Function '" <> name <> "' not yet implemented",
      "function call",
    ))
  }
}

/// Create a nested context for function evaluation
pub fn create_nested_context(
  parent: EvaluationContext,
  new_current: FhirValue,
) -> EvaluationContext {
  EvaluationContext(
    root: parent.root,
    current: new_current,
    variables: parent.variables,
    this_binding: parent.this_binding,
    index_binding: parent.index_binding,
    total_binding: parent.total_binding,
    functions: parent.functions,
    model: parent.model,
    trace_enabled: parent.trace_enabled,
    call_stack: parent.call_stack,
  )
}

/// Merge variable bindings from another context
pub fn merge_variables(
  target: EvaluationContext,
  source: EvaluationContext,
) -> EvaluationContext {
  let merged_vars = dict.merge(target.variables, source.variables)
  EvaluationContext(..target, variables: merged_vars)
}
