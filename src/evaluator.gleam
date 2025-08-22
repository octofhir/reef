import gleam/result
import gleam/list
import gleam/string
import gleam/dict
import gleam/option
import ast
import value.{type FhirValue, type Collection}
import context.{type EvaluationContext}
import error.{type EvaluationError}

/// Result type for FHIRPath evaluation
pub type EvaluatorResult = Result(Collection, EvaluationError)

/// Main evaluation function for FHIRPath expressions
pub fn evaluate(expression: ast.Expression, context: EvaluationContext) -> EvaluatorResult {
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
fn do_evaluate(expression: ast.Expression, context: EvaluationContext) -> EvaluatorResult {
  case expression {
    // Literals
    ast.BooleanLiteral(value) -> evaluate_boolean_literal(value, context)
    ast.StringLiteral(value) -> evaluate_string_literal(value, context)
    ast.IntegerLiteral(value) -> evaluate_integer_literal(value, context)
    ast.DecimalLiteral(value) -> evaluate_decimal_literal(value, context)
    ast.DateLiteral(value) -> evaluate_date_literal(value, context)
    ast.DateTimeLiteral(value) -> evaluate_datetime_literal(value, context)
    ast.TimeLiteral(value) -> evaluate_time_literal(value, context)
    ast.QuantityLiteral(value, unit) -> evaluate_quantity_literal(value, unit, context)
    
    // Path navigation
    ast.Identifier(name) -> evaluate_identifier(name, context)
    ast.PathExpression(base, path) -> evaluate_path(base, path, context)
    ast.IndexExpression(base, index) -> evaluate_index(base, index, context)
    
    // Binary operations
    ast.Addition(left, right) -> evaluate_binary_op("add", left, right, context)
    ast.Subtraction(left, right) -> evaluate_binary_op("subtract", left, right, context)
    ast.Multiplication(left, right) -> evaluate_binary_op("multiply", left, right, context)
    ast.Division(left, right) -> evaluate_binary_op("divide", left, right, context)
    ast.Modulo(left, right) -> evaluate_binary_op("mod", left, right, context)
    ast.Equal(left, right) -> evaluate_binary_op("equal", left, right, context)
    ast.NotEqual(left, right) -> evaluate_binary_op("not_equal", left, right, context)
    ast.LessThan(left, right) -> evaluate_binary_op("less_than", left, right, context)
    ast.LessOrEqual(left, right) -> evaluate_binary_op("less_or_equal", left, right, context)
    ast.GreaterThan(left, right) -> evaluate_binary_op("greater_than", left, right, context)
    ast.GreaterOrEqual(left, right) -> evaluate_binary_op("greater_or_equal", left, right, context)
    ast.And(left, right) -> evaluate_binary_op("and", left, right, context)
    ast.Or(left, right) -> evaluate_binary_op("or", left, right, context)
    ast.Xor(left, right) -> evaluate_binary_op("xor", left, right, context)
    ast.Union(left, right) -> evaluate_binary_op("union", left, right, context)
    ast.In(left, right) -> evaluate_binary_op("in", left, right, context)
    ast.Contains(left, right) -> evaluate_binary_op("contains", left, right, context)
    
    // Unary operations
    ast.UnaryMinus(expr) -> evaluate_unary_op("minus", expr, context)
    ast.Not(expr) -> evaluate_unary_op("not", expr, context)
    
    // Function calls
    ast.FunctionCall(name, args) -> evaluate_function_call(name, args, context)
    
    // Collections
    ast.EmptyCollection -> Ok([])
    ast.CollectionLiteral(items) -> evaluate_collection_literal(items, context)
    
    // Special cases
    ast.Parenthesized(expr) -> evaluate(expr, context)
    
    // Variable references
    ast.VariableRef(name) -> evaluate_variable_ref(name, context)
    
    // Type operations (placeholder)
    ast.Is(expr, type_name) -> evaluate_type_check("is", expr, type_name, context)
    ast.As(expr, type_name) -> evaluate_type_cast("as", expr, type_name, context)
  }
}

/// Evaluate a FHIRPath expression string with data
pub fn evaluate_with_data(expression_str: String, data: FhirValue) -> EvaluatorResult {
  case ast.parse_expression(expression_str) {
    Ok(expr) -> {
      let ctx = context.new_context(data)
        |> context.with_standard_functions
      evaluate(expr, ctx)
    }
    Error(parse_error) -> Error(error.runtime_error("Parse error: " <> parse_error, "expression parsing"))
  }
}

/// Evaluate multiple expressions in sequence
pub fn evaluate_collection(expressions: List(ast.Expression), context: EvaluationContext) -> EvaluatorResult {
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

fn evaluate_boolean_literal(value: Bool, _context: EvaluationContext) -> EvaluatorResult {
  Ok([value.Boolean(value)])
}

fn evaluate_string_literal(value: String, _context: EvaluationContext) -> EvaluatorResult {
  Ok([value.String(value)])
}

fn evaluate_integer_literal(value: Int, _context: EvaluationContext) -> EvaluatorResult {
  Ok([value.Integer(value)])
}

fn evaluate_decimal_literal(value: Float, _context: EvaluationContext) -> EvaluatorResult {
  Ok([value.Decimal(value)])
}

fn evaluate_date_literal(value: String, _context: EvaluationContext) -> EvaluatorResult {
  Ok([value.Date(value)])
}

fn evaluate_datetime_literal(value: String, _context: EvaluationContext) -> EvaluatorResult {
  Ok([value.DateTime(value)])
}

fn evaluate_time_literal(value: String, _context: EvaluationContext) -> EvaluatorResult {
  Ok([value.Time(value)])
}

fn evaluate_quantity_literal(val: Float, unit: String, _context: EvaluationContext) -> EvaluatorResult {
  Ok([value.Quantity(val, unit)])
}

// Path navigation functions

fn evaluate_identifier(name: String, context: EvaluationContext) -> EvaluatorResult {
  case name {
    // Special built-in identifiers
    "$this" -> case context.get_this(context) {
      option.Some(this_value) -> Ok([this_value])
      option.None -> Error(error.unknown_variable("this"))
    }
    "$index" -> case context.get_index(context) {
      option.Some(index_value) -> Ok([value.Integer(index_value)])
      option.None -> Error(error.unknown_variable("index"))
    }
    // Property access on current context
    _ -> extract_property_from_current(name, context)
  }
}

fn extract_property_from_current(property: String, context: EvaluationContext) -> EvaluatorResult {
  let current = context.get_current(context)
  case current {
    value.Object(properties) -> case dict.get(properties, property) {
      Ok(prop_value) -> Ok([prop_value])
      Error(_) -> Ok([])  // Property not found returns empty (FHIRPath semantics)
    }
    value.Array(items) -> {
      // For arrays, extract property from each item
      let extracted = list.filter_map(items, fn(item) {
        case item {
          value.Object(props) -> dict.get(props, property) |> result.to_option
          _ -> option.None
        }
      })
      Ok(extracted)
    }
    _ -> Ok([])  // Non-object current returns empty
  }
}

fn evaluate_path(base: ast.Expression, path: String, context: EvaluationContext) -> EvaluatorResult {
  case evaluate(base, context) {
    Ok(base_collection) -> {
      // Apply path to each item in the collection
      let results = list.map(base_collection, fn(item) {
        let new_context = context.with_current(context, item)
        extract_property_from_current(path, new_context)
      })
      
      case list.try_fold(results, [], fn(acc, result) {
        case result {
          Ok(items) -> Ok(list.append(acc, items))
          Error(e) -> Error(e)
        }
      }) {
        Ok(flattened) -> Ok(flattened)
        Error(e) -> Error(e)
      }
    }
    Error(e) -> Error(e)
  }
}

fn evaluate_index(base: ast.Expression, index: ast.Expression, context: EvaluationContext) -> EvaluatorResult {
  case evaluate(base, context), evaluate(index, context) {
    Ok(base_collection), Ok(index_collection) -> {
      case index_collection {
        [value.Integer(idx)] -> {
          case value.get_at(base_collection, idx) {
            Ok(item) -> Ok([item])
            Error(_) -> Ok([])  // Index out of bounds returns empty
          }
        }
        _ -> Error(error.type_error("Index must be a single integer", "index expression"))
      }
    }
    Error(e), _ -> Error(e)
    _, Error(e) -> Error(e)
  }
}

// Binary operation evaluation (placeholder)
fn evaluate_binary_op(op: String, left: ast.Expression, right: ast.Expression, context: EvaluationContext) -> EvaluatorResult {
  Error(error.runtime_error("Binary operator '" <> op <> "' not yet implemented", "binary operation"))
}

// Unary operation evaluation (placeholder)
fn evaluate_unary_op(op: String, expr: ast.Expression, context: EvaluationContext) -> EvaluatorResult {
  Error(error.runtime_error("Unary operator '" <> op <> "' not yet implemented", "unary operation"))
}

// Function call evaluation
fn evaluate_function_call(name: String, args: List(ast.Expression), context: EvaluationContext) -> EvaluatorResult {
  case context.resolve_function(context, name) {
    Ok(func) -> {
      // Evaluate all arguments
      case list.try_map(args, fn(arg) { evaluate(arg, context) }) {
        Ok(arg_collections) -> {
          // Flatten argument collections to single values for function call
          let flattened_args = list.map(arg_collections, fn(collection) {
            case collection {
              [single] -> single
              [] -> value.Empty
              multiple -> value.Array(multiple)
            }
          })
          
          let traced_context = context.push_call(context, name)
          case func(flattened_args, traced_context) {
            Ok(result) -> Ok(result)
            Error(e) -> Error(e)
          }
        }
        Error(e) -> Error(e)
      }
    }
    Error(e) -> Error(e)
  }
}

// Collection literal evaluation
fn evaluate_collection_literal(items: List(ast.Expression), context: EvaluationContext) -> EvaluatorResult {
  case list.try_map(items, fn(item) { evaluate(item, context) }) {
    Ok(collections) -> Ok(list.flatten(collections))
    Error(e) -> Error(e)
  }
}

// Variable reference evaluation
fn evaluate_variable_ref(name: String, context: EvaluationContext) -> EvaluatorResult {
  case context.get_variable(context, name) {
    Ok(var_value) -> Ok([var_value])
    Error(e) -> Error(e)
  }
}

// Type operations (placeholder)
fn evaluate_type_check(_op: String, _expr: ast.Expression, _type_name: String, _context: EvaluationContext) -> EvaluatorResult {
  Error(error.runtime_error("Type checking not yet implemented", "type operation"))
}

fn evaluate_type_cast(_op: String, _expr: ast.Expression, _type_name: String, _context: EvaluationContext) -> EvaluatorResult {
  Error(error.runtime_error("Type casting not yet implemented", "type operation"))
}

// Tracing functions
fn trace_evaluation_start(_expression: ast.Expression, _context: EvaluationContext) -> Nil {
  // Placeholder for tracing logic
  Nil
}

fn trace_evaluation_end(_expression: ast.Expression, _result: EvaluatorResult, _context: EvaluationContext) -> Nil {
  // Placeholder for tracing logic
  Nil
}