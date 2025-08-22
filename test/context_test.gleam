import gleeunit
import gleeunit/should
import gleam/list
import gleam/option
import value
import context
import error

pub fn main() {
  gleeunit.main()
}

// Context creation tests

pub fn new_context_test() {
  let root = value.String("test")
  let ctx = context.new_context(root)
  
  context.get_root(ctx)
  |> should.equal(root)
  
  context.get_current(ctx)
  |> should.equal(root)
  
  context.is_tracing_enabled(ctx)
  |> should.be_false
  
  context.get_call_stack(ctx)
  |> should.equal([])
}

pub fn with_current_test() {
  let root = value.String("root")
  let current = value.String("current")
  let ctx = context.new_context(root)
  let ctx2 = context.with_current(ctx, current)
  
  context.get_root(ctx2)
  |> should.equal(root)
  
  context.get_current(ctx2)
  |> should.equal(current)
}

pub fn with_tracing_test() {
  let ctx = context.new_context(value.String("test"))
  let ctx2 = context.with_tracing(ctx, True)
  
  context.is_tracing_enabled(ctx2)
  |> should.be_true
}

// Variable management tests

pub fn define_variable_test() {
  let ctx = context.new_context(value.Boolean(True))
  let ctx2 = context.define_variable(ctx, "myVar", value.String("test"))
  
  context.get_variable(ctx2, "myVar")
  |> should.be_ok
  |> should.equal(value.String("test"))
  
  context.has_variable(ctx2, "myVar")
  |> should.be_true
  
  context.has_variable(ctx2, "nonexistent")
  |> should.be_false
}

pub fn get_variable_not_found_test() {
  let ctx = context.new_context(value.Boolean(True))
  
  context.get_variable(ctx, "missing")
  |> should.be_error
  
  case context.get_variable(ctx, "missing") {
    Error(error.UnknownVariable("missing")) -> True
    _ -> False
  }
  |> should.be_true
}

pub fn undefine_variable_test() {
  let ctx = context.new_context(value.Boolean(True))
  let ctx2 = context.define_variable(ctx, "temp", value.Integer(42))
  let ctx3 = context.undefine_variable(ctx2, "temp")
  
  context.has_variable(ctx2, "temp")
  |> should.be_true
  
  context.has_variable(ctx3, "temp")
  |> should.be_false
}

pub fn get_variable_names_test() {
  let ctx = context.new_context(value.Boolean(True))
  let ctx2 = ctx
    |> context.define_variable("var1", value.String("a"))
    |> context.define_variable("var2", value.String("b"))
  
  let names = context.get_variable_names(ctx2)
  list.contains(names, "var1")
  |> should.be_true
  list.contains(names, "var2")
  |> should.be_true
}

// Iteration context tests

pub fn with_iteration_test() {
  let ctx = context.new_context(value.Boolean(True))
  let this_value = value.Integer(42)
  let index_value = 5
  let ctx2 = context.with_iteration(ctx, this_value, index_value)
  
  context.get_this(ctx2)
  |> should.equal(option.Some(this_value))
  
  context.get_index(ctx2)
  |> should.equal(option.Some(index_value))
}

pub fn clear_iteration_test() {
  let ctx = context.new_context(value.Boolean(True))
  let ctx2 = context.with_iteration(ctx, value.Integer(42), 5)
  let ctx3 = context.clear_iteration(ctx2)
  
  context.get_this(ctx3)
  |> should.equal(option.None)
  
  context.get_index(ctx3)
  |> should.equal(option.None)
}

// Function management tests

pub fn register_function_test() {
  let ctx = context.new_context(value.Boolean(True))
  let test_func = fn(_args, _ctx) { Ok([value.String("test")]) }
  let ctx2 = context.register_function(ctx, "testFunc", test_func)
  
  context.has_function(ctx2, "testFunc")
  |> should.be_true
  
  context.resolve_function(ctx2, "testFunc")
  |> should.be_ok
}

pub fn resolve_function_not_found_test() {
  let ctx = context.new_context(value.Boolean(True))
  
  context.resolve_function(ctx, "missing")
  |> should.be_error
  
  case context.resolve_function(ctx, "missing") {
    Error(error.UnknownFunction("missing")) -> True
    _ -> False
  }
  |> should.be_true
}

pub fn get_function_names_test() {
  let ctx = context.new_context(value.Boolean(True))
  let test_func = fn(_args, _ctx) { Ok([]) }
  let ctx2 = ctx
    |> context.register_function("func1", test_func)
    |> context.register_function("func2", test_func)
  
  let names = context.get_function_names(ctx2)
  list.contains(names, "func1")
  |> should.be_true
  list.contains(names, "func2")
  |> should.be_true
}

// Call stack tests

pub fn push_pop_call_test() {
  let ctx = context.new_context(value.Boolean(True))
  let ctx2 = context.push_call(ctx, "function1")
  let ctx3 = context.push_call(ctx2, "function2")
  
  context.get_call_stack(ctx3)
  |> should.equal(["function2", "function1"])
  
  let ctx4 = context.pop_call(ctx3)
  context.get_call_stack(ctx4)
  |> should.equal(["function1"])
  
  let ctx5 = context.pop_call(ctx4)
  context.get_call_stack(ctx5)
  |> should.equal([])
}

pub fn pop_empty_call_stack_test() {
  let ctx = context.new_context(value.Boolean(True))
  let ctx2 = context.pop_call(ctx)
  
  context.get_call_stack(ctx2)
  |> should.equal([])
}

// Standard functions test

pub fn with_standard_functions_test() {
  let ctx = context.new_context(value.Boolean(True))
  let ctx2 = context.with_standard_functions(ctx)
  
  context.has_function(ctx2, "empty")
  |> should.be_true
  
  context.has_function(ctx2, "exists")
  |> should.be_true
  
  context.has_function(ctx2, "where")
  |> should.be_true
  
  context.has_function(ctx2, "select")
  |> should.be_true
  
  context.has_function(ctx2, "first")
  |> should.be_true
  
  context.has_function(ctx2, "last")
  |> should.be_true
  
  context.has_function(ctx2, "count")
  |> should.be_true
}

pub fn empty_function_test() {
  let ctx = context.new_context(value.Boolean(True))
  let ctx2 = context.with_standard_functions(ctx)
  
  case context.resolve_function(ctx2, "empty") {
    Ok(empty_func) -> {
      case empty_func([], ctx2) {
        Ok(result) -> result |> should.equal([])
        Error(_) -> should.fail()
      }
    }
    Error(_) -> should.fail()
  }
}

// Context nesting tests

pub fn create_nested_context_test() {
  let root = value.String("root")
  let current = value.String("current")
  let new_current = value.String("new_current")
  
  let parent = context.new_context(root)
    |> context.with_current(current)
    |> context.define_variable("shared", value.Integer(42))
  
  let nested = context.create_nested_context(parent, new_current)
  
  context.get_root(nested)
  |> should.equal(root)
  
  context.get_current(nested)
  |> should.equal(new_current)
  
  context.get_variable(nested, "shared")
  |> should.be_ok
  |> should.equal(value.Integer(42))
}

pub fn merge_variables_test() {
  let target = context.new_context(value.Boolean(True))
    |> context.define_variable("var1", value.String("target"))
    |> context.define_variable("shared", value.String("target_shared"))
  
  let source = context.new_context(value.Boolean(False))
    |> context.define_variable("var2", value.String("source"))
    |> context.define_variable("shared", value.String("source_shared"))
  
  let merged = context.merge_variables(target, source)
  
  context.get_variable(merged, "var1")
  |> should.be_ok
  |> should.equal(value.String("target"))
  
  context.get_variable(merged, "var2")
  |> should.be_ok
  |> should.equal(value.String("source"))
  
  // Source should override target for shared variables
  context.get_variable(merged, "shared")
  |> should.be_ok
  |> should.equal(value.String("source_shared"))
}