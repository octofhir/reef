import gleam/dict
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import reef_fhirpath/ast
import reef_fhirpath/context.{type EvaluationContext}
import reef_fhirpath/error.{type EvaluationError}
import reef_fhirpath/indexing
import reef_fhirpath/navigation
import reef_fhirpath/operators
import reef_fhirpath/parser
import reef_fhirpath/value.{type Collection, type FhirValue}

/// Result type for FHIRPath evaluation
pub type EvaluatorResult =
  Result(Collection, EvaluationError)

/// Main evaluation function for FHIRPath expressions
pub fn evaluate(
  expression: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  case context.trace_enabled {
    True -> {
      let _ = trace_evaluation_start(expression, context)
      let result = do_evaluate(expression, context)
      let _ = trace_evaluation_end(expression, result, context)
      result
    }
    False -> do_evaluate(expression, context)
  }
}

/// Core evaluation logic without tracing
fn do_evaluate(
  expression: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  case expression {
    // Literals
    ast.BooleanLiteral(value) -> evaluate_boolean_literal(value, context)
    ast.StringLiteral(value) -> evaluate_string_literal(value, context)
    ast.IntegerLiteral(value) -> evaluate_integer_literal(value, context)
    ast.DecimalLiteral(value) -> evaluate_decimal_literal(value, context)
    ast.DateLiteral(value) -> evaluate_date_literal(value, context)
    ast.DateTimeLiteral(value) -> evaluate_datetime_literal(value, context)
    ast.TimeLiteral(value) -> evaluate_time_literal(value, context)
    ast.QuantityLiteral(value, unit) ->
      evaluate_quantity_literal(value, unit, context)

    // Path navigation
    ast.Identifier(name) -> evaluate_identifier(name, context)
    ast.PathExpression(base, path) -> evaluate_path(base, path, context)
    ast.IndexExpression(base, index) -> evaluate_index(base, index, context)

    // Binary operations
    ast.Addition(left, right) -> evaluate_binary_op("add", left, right, context)
    ast.Subtraction(left, right) ->
      evaluate_binary_op("subtract", left, right, context)
    ast.Multiplication(left, right) ->
      evaluate_binary_op("multiply", left, right, context)
    ast.Division(left, right) ->
      evaluate_binary_op("divide", left, right, context)
    ast.IntegerDivision(left, right) ->
      evaluate_binary_op("int_divide", left, right, context)
    ast.Modulo(left, right) -> evaluate_binary_op("mod", left, right, context)
    ast.Equal(left, right) -> evaluate_binary_op("equal", left, right, context)
    ast.NotEqual(left, right) ->
      evaluate_binary_op("not_equal", left, right, context)
    ast.LessThan(left, right) ->
      evaluate_binary_op("less_than", left, right, context)
    ast.LessThanOrEqual(left, right) ->
      evaluate_binary_op("less_or_equal", left, right, context)
    ast.GreaterThan(left, right) ->
      evaluate_binary_op("greater_than", left, right, context)
    ast.GreaterThanOrEqual(left, right) ->
      evaluate_binary_op("greater_or_equal", left, right, context)
    ast.And(left, right) -> evaluate_binary_op("and", left, right, context)
    ast.Or(left, right) -> evaluate_binary_op("or", left, right, context)
    ast.Xor(left, right) -> evaluate_binary_op("xor", left, right, context)
    ast.Implies(left, right) ->
      evaluate_binary_op("implies", left, right, context)
    ast.Union(left, right) -> evaluate_binary_op("union", left, right, context)
    ast.In(left, right) -> evaluate_binary_op("in", left, right, context)
    ast.Contains(left, right) ->
      evaluate_binary_op("contains", left, right, context)

    // Unary operations
    ast.UnaryMinus(expression) ->
      evaluate_unary_op("minus", expression, context)
    ast.UnaryPlus(expression) -> evaluate_unary_op("plus", expression, context)
    ast.Not(expression) -> evaluate_unary_op("not", expression, context)

    // Function calls: a bare call operates on the current focus; a method call
    // operates on its evaluated focus collection.
    ast.FunctionCall(name, arguments) ->
      call_function(name, [context.get_current(context)], arguments, context)
    ast.MethodCall(focus, name, arguments) ->
      case evaluate(focus, context) {
        Ok(focus_collection) ->
          call_function(name, focus_collection, arguments, context)
        Error(e) -> Error(e)
      }

    // Collections
    ast.EmptyCollection -> Ok([])
    ast.CollectionLiteral(items) -> evaluate_collection_literal(items, context)

    // Special cases
    ast.Parenthesized(expression) -> evaluate(expression, context)

    // Type operations (placeholder)
    ast.Is(expression, type_name) ->
      evaluate_type_check("is", expression, type_name, context)
    ast.As(expression, type_name) ->
      evaluate_type_cast("as", expression, type_name, context)
  }
}

/// Evaluate a FHIRPath expression string with data
pub fn evaluate_with_data(
  expression_str: String,
  data: FhirValue,
) -> EvaluatorResult {
  case parser.parse_expression(expression_str) {
    Ok(expr) -> {
      let ctx =
        context.new_context(data)
        |> context.with_standard_functions
      evaluate(expr, ctx)
    }
    Error(parse_error) ->
      Error(error.runtime_error(
        "Parse error: " <> string.inspect(parse_error),
        "expression parsing",
      ))
  }
}

/// Evaluate multiple expressions in sequence
pub fn evaluate_collection(
  expressions: List(ast.Expression),
  context: EvaluationContext,
) -> EvaluatorResult {
  case expressions {
    [] -> Ok([])
    [single] -> evaluate(single, context)
    multiple -> {
      case list.try_map(multiple, fn(expr) { evaluate(expr, context) }) {
        Ok(results) -> Ok(list.flatten(results))
        Error(e) -> Error(e)
      }
    }
  }
}

// Literal evaluation functions

fn evaluate_boolean_literal(
  value: Bool,
  _context: EvaluationContext,
) -> EvaluatorResult {
  Ok([value.Boolean(value)])
}

fn evaluate_string_literal(
  value: String,
  _context: EvaluationContext,
) -> EvaluatorResult {
  Ok([value.String(value)])
}

fn evaluate_integer_literal(
  value: Int,
  _context: EvaluationContext,
) -> EvaluatorResult {
  Ok([value.Integer(value)])
}

fn evaluate_decimal_literal(
  value: Float,
  _context: EvaluationContext,
) -> EvaluatorResult {
  Ok([value.Decimal(value)])
}

fn evaluate_date_literal(
  value: String,
  _context: EvaluationContext,
) -> EvaluatorResult {
  Ok([value.Date(value)])
}

fn evaluate_datetime_literal(
  value: String,
  _context: EvaluationContext,
) -> EvaluatorResult {
  Ok([value.DateTime(value)])
}

fn evaluate_time_literal(
  value: String,
  _context: EvaluationContext,
) -> EvaluatorResult {
  Ok([value.Time(value)])
}

fn evaluate_quantity_literal(
  val: Float,
  unit: String,
  _context: EvaluationContext,
) -> EvaluatorResult {
  Ok([value.Quantity(val, unit)])
}

// Path navigation functions

fn evaluate_identifier(
  name: String,
  context: EvaluationContext,
) -> EvaluatorResult {
  navigation.navigate_identifier(name, context)
}

fn extract_property_from_current(
  property: String,
  context: EvaluationContext,
) -> EvaluatorResult {
  let current = context.get_current(context)
  case current {
    value.Object(properties) ->
      case dict.get(properties, property) {
        Ok(prop_value) -> Ok([prop_value])
        Error(_) -> Ok([])
        // Property not found returns empty (FHIRPath semantics)
      }
    value.Array(items) -> {
      // For arrays, extract property from each item
      let extracted =
        list.filter_map(items, fn(item) {
          case item {
            value.Object(props) -> dict.get(props, property)
            _ -> Error(Nil)
          }
        })
      Ok(extracted)
    }
    _ -> Ok([])
    // Non-object current returns empty
  }
}

fn evaluate_path(
  base: ast.Expression,
  path: String,
  context: EvaluationContext,
) -> EvaluatorResult {
  case evaluate(base, context) {
    Ok(base_collection) -> {
      // Apply path to each item in the collection using navigation module
      let results =
        list.map(base_collection, fn(item) {
          navigation.navigate_path(item, path)
        })

      case
        list.try_fold(results, [], fn(acc, result) {
          case result {
            Ok(items) -> Ok(list.append(acc, items))
            Error(e) -> Error(e)
          }
        })
      {
        Ok(flattened) -> Ok(flattened)
        Error(e) -> Error(e)
      }
    }
    Error(e) -> Error(e)
  }
}

fn evaluate_index(
  base: ast.Expression,
  index: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  case evaluate(base, context), evaluate(index, context) {
    Ok(base_collection), Ok(index_collection) -> {
      case index_collection {
        [value.Integer(idx)] -> indexing.get_by_index(base_collection, idx)
        _ ->
          Error(error.type_error(
            "Index must be a single integer",
            "index expression",
          ))
      }
    }
    Error(e), _ -> Error(e)
    _, Error(e) -> Error(e)
  }
}

// Binary operation evaluation: evaluate both operands, then apply the operator
// semantics from the operators module (pure over the resulting collections).
fn evaluate_binary_op(
  op: String,
  left: ast.Expression,
  right: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  use l <- result.try(evaluate(left, context))
  use r <- result.try(evaluate(right, context))
  operators.apply_binary(op, l, r)
}

// Unary operation evaluation.
fn evaluate_unary_op(
  op: String,
  expr: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  use operand <- result.try(evaluate(expr, context))
  operators.apply_unary(op, operand)
}

// Function call evaluation. `focus` is the input collection the function
// operates on; `args` are unevaluated so lambda functions can evaluate them
// once per focus item (with $this bound to the item).
fn call_function(
  name: String,
  focus: Collection,
  args: List(ast.Expression),
  context: EvaluationContext,
) -> EvaluatorResult {
  // FHIRPath treats a `.value` navigation that hit nothing as an empty focus;
  // strip the sentinel Empty so `{}.exists()` etc. behave.
  let focus = list.filter(focus, fn(v) { v != value.Empty })
  case name, args {
    "empty", [] -> Ok([value.Boolean(focus == [])])
    "exists", [] -> Ok([value.Boolean(focus != [])])
    "exists", [criteria] ->
      case filter_focus(focus, criteria, context) {
        Ok(kept) -> Ok([value.Boolean(kept != [])])
        Error(e) -> Error(e)
      }
    "count", [] -> Ok([value.Integer(list.length(focus))])
    "first", [] ->
      Ok(case focus {
        [x, ..] -> [x]
        [] -> []
      })
    "last", [] ->
      Ok(case list.last(focus) {
        Ok(x) -> [x]
        Error(_) -> []
      })
    "tail", [] ->
      Ok(case focus {
        [_, ..rest] -> rest
        [] -> []
      })
    "single", [] ->
      case focus {
        [] -> Ok([])
        [x] -> Ok([x])
        _ ->
          Error(error.runtime_error(
            "single() expected at most one item",
            "function call",
          ))
      }
    "distinct", [] -> Ok(distinct(focus))
    "isDistinct", [] ->
      Ok([value.Boolean(list.length(distinct(focus)) == list.length(focus))])
    "skip", [n] -> with_int_arg(n, context, fn(k) { Ok(list.drop(focus, k)) })
    "take", [n] -> with_int_arg(n, context, fn(k) { Ok(list.take(focus, k)) })
    "not", [] ->
      case focus {
        [] -> Ok([])
        [value.Boolean(b)] -> Ok([value.Boolean(!b)])
        _ ->
          Error(error.type_error("not() requires a Boolean", "function call"))
      }
    "where", [criteria] -> filter_focus(focus, criteria, context)
    "select", [projection] -> select_focus(focus, projection, context)
    "all", [criteria] ->
      case filter_focus(focus, criteria, context) {
        Ok(kept) -> Ok([value.Boolean(list.length(kept) == list.length(focus))])
        Error(e) -> Error(e)
      }
    _, _ ->
      Error(error.runtime_error(
        "Function '" <> name <> "' is not supported",
        "function call",
      ))
  }
}

/// Evaluate `criteria` against each focus item (with $this bound) and keep the
/// items for which it yields a single `true`.
fn filter_focus(
  focus: Collection,
  criteria: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  fold_items(focus, [], fn(acc, item, index) {
    case evaluate(criteria, item_context(context, item, index)) {
      Ok([value.Boolean(True)]) -> Ok(list.append(acc, [item]))
      Ok(_) -> Ok(acc)
      Error(e) -> Error(e)
    }
  })
}

/// Evaluate `projection` against each focus item and concatenate the results.
fn select_focus(
  focus: Collection,
  projection: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  fold_items(focus, [], fn(acc, item, index) {
    case evaluate(projection, item_context(context, item, index)) {
      Ok(result) -> Ok(list.append(acc, result))
      Error(e) -> Error(e)
    }
  })
}

fn item_context(
  context: EvaluationContext,
  item: FhirValue,
  index: Int,
) -> EvaluationContext {
  context.create_nested_context(context, item)
  |> context.with_iteration(item, index)
}

fn fold_items(
  items: Collection,
  acc: Collection,
  f: fn(Collection, FhirValue, Int) -> EvaluatorResult,
) -> EvaluatorResult {
  fold_items_loop(items, acc, 0, f)
}

fn fold_items_loop(
  items: Collection,
  acc: Collection,
  index: Int,
  f: fn(Collection, FhirValue, Int) -> EvaluatorResult,
) -> EvaluatorResult {
  case items {
    [] -> Ok(acc)
    [item, ..rest] ->
      case f(acc, item, index) {
        Ok(next_acc) -> fold_items_loop(rest, next_acc, index + 1, f)
        Error(e) -> Error(e)
      }
  }
}

fn with_int_arg(
  arg: ast.Expression,
  context: EvaluationContext,
  f: fn(Int) -> EvaluatorResult,
) -> EvaluatorResult {
  case evaluate(arg, context) {
    Ok([value.Integer(n)]) -> f(n)
    Ok(_) ->
      Error(error.type_error(
        "expected a single integer argument",
        "function call",
      ))
    Error(e) -> Error(e)
  }
}

fn distinct(items: Collection) -> Collection {
  list.fold(items, [], fn(acc, item) {
    case list.contains(acc, item) {
      True -> acc
      False -> list.append(acc, [item])
    }
  })
}

// Collection literal evaluation
fn evaluate_collection_literal(
  items: List(ast.Expression),
  context: EvaluationContext,
) -> EvaluatorResult {
  case list.try_map(items, fn(item) { evaluate(item, context) }) {
    Ok(collections) -> Ok(list.flatten(collections))
    Error(e) -> Error(e)
  }
}

// Type operations (placeholder)
fn evaluate_type_check(
  _op: String,
  _expr: ast.Expression,
  _type_name: String,
  _context: EvaluationContext,
) -> EvaluatorResult {
  Error(error.runtime_error(
    "Type checking not yet implemented",
    "type operation",
  ))
}

fn evaluate_type_cast(
  _op: String,
  _expr: ast.Expression,
  _type_name: String,
  _context: EvaluationContext,
) -> EvaluatorResult {
  Error(error.runtime_error(
    "Type casting not yet implemented",
    "type operation",
  ))
}

// Tracing functions
fn trace_evaluation_start(
  _expression: ast.Expression,
  _context: EvaluationContext,
) -> Nil {
  // Placeholder for tracing logic
  Nil
}

fn trace_evaluation_end(
  _expression: ast.Expression,
  _result: EvaluatorResult,
  _context: EvaluationContext,
) -> Nil {
  // Placeholder for tracing logic
  Nil
}
