import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/option
import gleam/order
import gleam/result
import gleam/string
import reef_fhirpath/ast
import reef_fhirpath/context.{type EvaluationContext}
import reef_fhirpath/datetime.{type Temporal}
import reef_fhirpath/error.{type EvaluationError}
import reef_fhirpath/indexing
import reef_fhirpath/model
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
    ast.Equivalent(left, right) ->
      evaluate_binary_op("equivalent", left, right, context)
    ast.NotEquivalent(left, right) ->
      evaluate_binary_op("not_equivalent", left, right, context)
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
    ast.Concatenate(left, right) ->
      evaluate_binary_op("concat", left, right, context)
    ast.VariableRef(name) -> evaluate_variable(name, context)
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
  evaluate_with_model(expression_str, data, model.empty())
}

/// Evaluate an expression against `data`, using `provider` for type-aware
/// navigation (choice types, declared primitive types, `is`/`as`/`ofType`).
pub fn evaluate_with_model(
  expression_str: String,
  data: FhirValue,
  provider: model.ModelProvider,
) -> EvaluatorResult {
  case parser.parse_expression(expression_str) {
    Ok(expr) -> {
      // Reset any variables defined by a previous evaluation.
      let _ = clear_vars()
      let ctx =
        context.new_context(data)
        |> context.with_standard_functions
        |> context.with_model(provider)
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

fn evaluate_path(
  base: ast.Expression,
  path: String,
  context: EvaluationContext,
) -> EvaluatorResult {
  case evaluate(base, context) {
    Ok(base_collection) -> {
      // Navigate the path on each item, tagging the children with their
      // declared FHIR type from the model provider (a no-op under empty()).
      let results =
        list.map(base_collection, fn(item) {
          case navigation.navigate_path(item, path) {
            Ok(children) -> Ok(tag_children(item, path, children, context))
            Error(e) -> Error(e)
          }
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

/// Tag navigated children with the declared type of `parent.element`, when the
/// model provider knows it. Under the default empty provider this returns the
/// children unchanged.
fn tag_children(
  parent: FhirValue,
  element: String,
  children: Collection,
  context: EvaluationContext,
) -> Collection {
  case parent_type_name(parent) {
    "" -> children
    ptype -> {
      let model = context.get_model(context)
      case model.element_type(ptype, element) {
        option.Some(t) -> list.map(children, fn(c) { value.tag(c, t) })
        option.None -> children
      }
    }
  }
}

/// The FHIR type name of a value: its tag if present, else the resourceType of
/// an object, else "" (unknown).
fn parent_type_name(v: FhirValue) -> String {
  case value.type_of(v) {
    option.Some(t) -> t.name
    option.None ->
      case value.untag(v) {
        value.Object(props) ->
          case dict.get(props, "resourceType") {
            Ok(value.String(rt)) -> rt
            _ -> ""
          }
        _ -> ""
      }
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
  focus_raw: Collection,
  args: List(ast.Expression),
  context: EvaluationContext,
) -> EvaluatorResult {
  // FHIRPath treats a `.value` navigation that hit nothing as an empty focus;
  // strip the sentinel Empty so `{}.exists()` etc. behave.
  let tagged = list.filter(focus_raw, fn(v) { v != value.Empty })
  // Most functions consume the structural value, so realise model-typed
  // primitives (a FHIR date/decimal stored as a String) up front. The
  // type-reflection functions (is/as/ofType/type) instead read the tag from
  // `tagged` below.
  let focus = list.map(tagged, value.materialize)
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
    "repeat", [projection] -> repeat_focus(focus, projection, True, context)
    "repeatAll", [projection] -> repeat_focus(focus, projection, False, context)
    "aggregate", [agg] -> aggregate_focus(focus, agg, option.None, context)
    "aggregate", [agg, init] ->
      case evaluate(init, context) {
        Ok(init_val) ->
          aggregate_focus(
            focus,
            agg,
            list.first(init_val) |> option.from_result,
            context,
          )
        Error(e) -> Error(e)
      }

    // --- string functions ---
    "length", [] ->
      on_string(focus, fn(s) { [value.Integer(string.length(s))] })
    "upper", [] ->
      on_string(focus, fn(s) { [value.String(string.uppercase(s))] })
    "lower", [] ->
      on_string(focus, fn(s) { [value.String(string.lowercase(s))] })
    "toChars", [] ->
      on_string(focus, fn(s) { list.map(string.to_graphemes(s), value.String) })
    "startsWith", [arg] -> string_pred(focus, arg, context, string.starts_with)
    "endsWith", [arg] -> string_pred(focus, arg, context, string.ends_with)
    "contains", [arg] -> string_pred(focus, arg, context, string.contains)
    "matches", [arg] -> string_pred(focus, arg, context, regex_match)
    "indexOf", [arg] ->
      string_with_arg(focus, arg, context, fn(s, sub) {
        [value.Integer(index_of(s, sub))]
      })
    "replace", [a1, a2] ->
      string_with_two(focus, a1, a2, context, fn(s, pat, sub) {
        [value.String(fhir_replace(s, pat, sub))]
      })
    "substring", [start] ->
      string_with_int(focus, start, context, fn(s, from) {
        substring(s, from, string.length(s) - from)
      })
    "substring", [start, len] ->
      string_with_two_ints(focus, start, len, context, fn(s, from, count) {
        substring(s, from, count)
      })

    // --- math functions ---
    "abs", [] ->
      on_number(focus, fn(i) { value.Integer(int.absolute_value(i)) }, fn(f) {
        value.Decimal(float.absolute_value(f))
      })
    "ceiling", [] ->
      on_number(focus, value.Integer, fn(f) {
        value.Integer(float.truncate(float.ceiling(f)))
      })
    "floor", [] ->
      on_number(focus, value.Integer, fn(f) {
        value.Integer(float.truncate(float.floor(f)))
      })
    "round", [] -> math_round(focus, 0, context)
    "round", [precision] ->
      case eval_single_int(precision, context) {
        Ok(option.Some(p)) -> math_round(focus, p, context)
        Ok(option.None) -> Ok([])
        Error(e) -> Error(e)
      }
    "sqrt", [] ->
      on_float(focus, fn(f) {
        case float.square_root(f) {
          Ok(r) -> [value.Decimal(r)]
          Error(_) -> []
        }
      })
    "power", [exp] ->
      case as_float(focus), eval_single_float(exp, context) {
        Ok(option.Some(base)), Ok(option.Some(e)) ->
          case float.power(base, e) {
            Ok(r) -> Ok([value.Decimal(r)])
            Error(_) -> Ok([])
          }
        Ok(option.None), _ -> Ok([])
        _, Ok(option.None) -> Ok([])
        Error(e), _ -> Error(e)
        _, Error(e) -> Error(e)
      }

    // --- conversion functions ---
    "toInteger", [] -> convert_one(focus, to_integer)
    "toDecimal", [] -> convert_one(focus, to_decimal)
    "toString", [] -> convert_one(focus, to_string_value)
    "toBoolean", [] -> convert_one(focus, to_boolean)
    "convertsToInteger", [] -> converts_to(focus, to_integer)
    "convertsToDecimal", [] -> converts_to(focus, to_decimal)
    "convertsToString", [] -> converts_to(focus, to_string_value)
    "convertsToBoolean", [] -> converts_to(focus, to_boolean)
    "toQuantity", [] -> convert_one(focus, to_quantity)
    "convertsToQuantity", [] -> converts_to(focus, to_quantity)
    "toDate", [] -> convert_one(focus, to_date)
    "toDateTime", [] -> convert_one(focus, to_datetime)
    "toTime", [] -> convert_one(focus, to_time)
    "convertsToDate", [] -> converts_to(focus, to_date)
    "convertsToDateTime", [] -> converts_to(focus, to_datetime)
    "convertsToTime", [] -> converts_to(focus, to_time)

    // --- variables ---
    "defineVariable", [name_expr, value_expr] ->
      define_variable(focus, name_expr, value_expr, context)

    // --- current date/time + type filtering ---
    "today", [] -> Ok([value.Date(ffi_today())])
    "now", [] -> Ok([value.DateTime(ffi_now())])
    "timeOfDay", [] -> Ok([value.Time(time_of_day())])

    // --- FHIR primitive accessors ---
    // In reef, a FHIR primitive is stored as its scalar value directly, so
    // getValue() is the identity and hasValue() tests for a single primitive.
    "getValue", [] -> Ok(focus)
    "hasValue", [] ->
      case focus {
        [single] -> Ok([value.Boolean(is_primitive(single))])
        _ -> Ok([value.Boolean(False)])
      }
    "ofType", [type_expr] -> {
      let wanted = type_name_of(type_expr)
      let model = context.get_model(context)
      Ok(list.filter(tagged, fn(v) { type_matches(wanted, v, model) }))
    }

    // --- reflection + sorting ---
    "type", [] -> Ok(list.map(tagged, type_info))
    "sort", [] -> Ok(list.sort(focus, fhir_compare))
    "sort", [key] -> sort_by(focus, key, context)

    // --- collection functions ---
    // rhs is materialised to match `focus` so equality-based set operations
    // don't treat a model-tagged value as distinct from its plain form.
    "combine", [other] ->
      case eval_materialized(other, context) {
        Ok(rhs) -> Ok(list.append(focus, rhs))
        Error(e) -> Error(e)
      }
    "union", [other] ->
      case eval_materialized(other, context) {
        Ok(rhs) -> Ok(distinct(list.append(focus, rhs)))
        Error(e) -> Error(e)
      }
    "intersect", [other] ->
      case eval_materialized(other, context) {
        Ok(rhs) ->
          Ok(distinct(list.filter(focus, fn(x) { list.contains(rhs, x) })))
        Error(e) -> Error(e)
      }
    "exclude", [other] ->
      case eval_materialized(other, context) {
        Ok(rhs) -> Ok(list.filter(focus, fn(x) { !list.contains(rhs, x) }))
        Error(e) -> Error(e)
      }
    "subsetOf", [other] ->
      case eval_materialized(other, context) {
        Ok(rhs) ->
          Ok([value.Boolean(list.all(focus, fn(x) { list.contains(rhs, x) }))])
        Error(e) -> Error(e)
      }
    "supersetOf", [other] ->
      case eval_materialized(other, context) {
        Ok(rhs) ->
          Ok([value.Boolean(list.all(rhs, fn(x) { list.contains(focus, x) }))])
        Error(e) -> Error(e)
      }
    "allTrue", [] -> Ok([value.Boolean(list.all(focus, is_true))])
    "anyTrue", [] -> Ok([value.Boolean(list.any(focus, is_true))])
    "allFalse", [] -> Ok([value.Boolean(list.all(focus, is_false))])
    "anyFalse", [] -> Ok([value.Boolean(list.any(focus, is_false))])

    // --- coalesce(a, b, ...): first argument that evaluates non-empty ---
    "coalesce", args -> coalesce_args(args, context)

    // --- iif(condition, then [, else]) ---
    "iif", [cond, then_expr] -> iif(cond, then_expr, option.None, context)
    "iif", [cond, then_expr, else_expr] ->
      iif(cond, then_expr, option.Some(else_expr), context)

    // --- more string functions ---
    "trim", [] -> on_string(focus, fn(s) { [value.String(string.trim(s))] })
    "split", [sep] ->
      string_with_arg(focus, sep, context, fn(s, delim) {
        list.map(string.split(s, delim), value.String)
      })
    "join", [] -> join_focus(focus, "")
    "join", [sep] ->
      case eval_single_string(sep, context) {
        Ok(option.Some(delim)) -> join_focus(focus, delim)
        Ok(option.None) -> Ok([])
        Error(e) -> Error(e)
      }
    "lastIndexOf", [arg] ->
      string_with_arg(focus, arg, context, fn(s, sub) {
        [value.Integer(last_index_of(s, sub))]
      })
    "matchesFull", [arg] -> string_pred(focus, arg, context, regex_match_full)
    "encode", [arg] ->
      string_with_arg(focus, arg, context, fn(s, enc) {
        case ffi_encode(s, enc) {
          Ok(out) -> [value.String(out)]
          Error(_) -> []
        }
      })
    "decode", [arg] ->
      string_with_arg(focus, arg, context, fn(s, enc) {
        case ffi_decode(s, enc) {
          Ok(out) -> [value.String(out)]
          Error(_) -> []
        }
      })
    "replaceMatches", [a1, a2] ->
      string_with_two(focus, a1, a2, context, fn(s, pat, sub) {
        [value.String(regex_replace(s, pat, sub))]
      })
    "escape", [arg] ->
      string_with_arg(focus, arg, context, fn(s, kind) {
        [value.String(escape_str(s, kind))]
      })
    "unescape", [arg] ->
      string_with_arg(focus, arg, context, fn(s, kind) {
        [value.String(unescape_str(s, kind))]
      })

    // --- more math functions ---
    "truncate", [] ->
      on_number(focus, value.Integer, fn(f) { value.Integer(float.truncate(f)) })
    "ln", [] -> float_result(focus, ffi_ln)
    "exp", [] -> float_result(focus, ffi_exp)
    "log", [base] ->
      case as_float(focus), eval_single_float(base, context) {
        Ok(option.Some(x)), Ok(option.Some(b)) ->
          case ffi_log(x, b) {
            Ok(r) -> Ok([value.Decimal(r)])
            Error(_) -> Ok([])
          }
        Ok(option.None), _ -> Ok([])
        _, Ok(option.None) -> Ok([])
        Error(e), _ -> Error(e)
        _, Error(e) -> Error(e)
      }

    // --- long is Integer on the BEAM (arbitrary precision) ---
    "toLong", [] -> convert_one(focus, to_integer)
    "convertsToLong", [] -> converts_to(focus, to_integer)

    // --- trace(name [, projection]): passthrough (side effect ignored) ---
    "trace", [_name] -> Ok(focus)
    "trace", [_name, _projection] -> Ok(focus)

    // --- date/time component functions ---
    "yearOf", [] -> temporal_component(focus, fn(t) { t.year })
    "monthOf", [] -> temporal_component(focus, fn(t) { t.month })
    "dayOf", [] -> temporal_component(focus, fn(t) { t.day })
    "hourOf", [] -> temporal_component(focus, fn(t) { t.hour })
    "minuteOf", [] -> temporal_component(focus, fn(t) { t.minute })
    "secondOf", [] -> temporal_component(focus, fn(t) { t.second })
    "millisecondOf", [] -> temporal_component(focus, fn(t) { t.millisecond })
    "timezoneOffsetOf", [] -> temporal_component(focus, fn(t) { t.tz_minutes })

    // --- tree navigation ---
    "children", [] -> Ok(children_of(focus))
    "descendants", [] -> Ok(descendants_of(focus))

    // --- type operators in function form: x.is(Type) / x.as(Type) ---
    "is", [type_expr] ->
      type_fn(tagged, type_expr, context, fn(matches, _v) {
        [value.Boolean(matches)]
      })
    "as", [type_expr] ->
      type_fn(tagged, type_expr, context, fn(matches, v) {
        case matches {
          True -> [v]
          False -> []
        }
      })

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

/// `aggregate(agg [, init])`: fold `agg` over the focus, threading the running
/// value through `$total` while `$this`/`$index` iterate the collection.
fn aggregate_focus(
  focus: Collection,
  agg: ast.Expression,
  initial: option.Option(FhirValue),
  context: EvaluationContext,
) -> EvaluatorResult {
  aggregate_loop(focus, agg, initial, 0, context)
}

fn aggregate_loop(
  items: Collection,
  agg: ast.Expression,
  total: option.Option(FhirValue),
  index: Int,
  context: EvaluationContext,
) -> EvaluatorResult {
  case items {
    [] ->
      case total {
        option.Some(v) -> Ok([v])
        option.None -> Ok([])
      }
    [item, ..rest] -> {
      let ctx = item_context(context, item, index) |> context.with_total(total)
      case evaluate(agg, ctx) {
        Ok(result) ->
          aggregate_loop(
            rest,
            agg,
            list.first(result) |> option.from_result,
            index + 1,
            context,
          )
        Error(e) -> Error(e)
      }
    }
  }
}

/// `repeat(projection)` / `repeatAll(projection)`: transitive closure of the
/// projection over the focus. `dedup` (repeat) drops items already seen and
/// terminates at a fixpoint; `repeatAll` keeps every item and relies on the
/// fuel guard to reject non-terminating projections.
fn repeat_focus(
  focus: Collection,
  projection: ast.Expression,
  dedup: Bool,
  context: EvaluationContext,
) -> EvaluatorResult {
  let frontier = case dedup {
    True -> distinct(focus)
    False -> focus
  }
  // `repeat` returns only the projected items, never the seed focus, so the
  // result starts empty while `seen` (for dedup) tracks the seed too.
  repeat_loop(frontier, projection, dedup, [], frontier, context, 1000)
}

fn repeat_loop(
  frontier: Collection,
  projection: ast.Expression,
  dedup: Bool,
  result: Collection,
  seen: Collection,
  context: EvaluationContext,
  fuel: Int,
) -> EvaluatorResult {
  case fuel <= 0 {
    True ->
      Error(error.runtime_error(
        "repeat: iteration limit exceeded (possible infinite projection)",
        "function call",
      ))
    False ->
      case frontier {
        [] -> Ok(result)
        _ ->
          case project_all(frontier, projection, context) {
            Error(e) -> Error(e)
            Ok(outputs) -> {
              let next = case dedup {
                True ->
                  distinct(
                    list.filter(outputs, fn(v) { !list.contains(seen, v) }),
                  )
                False -> outputs
              }
              case next {
                [] -> Ok(result)
                _ ->
                  repeat_loop(
                    next,
                    projection,
                    dedup,
                    list.append(result, next),
                    list.append(seen, next),
                    context,
                    fuel - 1,
                  )
              }
            }
          }
      }
  }
}

/// Evaluate `projection` against every item and concatenate the results.
fn project_all(
  items: Collection,
  projection: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  fold_items(items, [], fn(acc, item, index) {
    case evaluate(projection, item_context(context, item, index)) {
      Ok(result) -> Ok(list.append(acc, result))
      Error(e) -> Error(e)
    }
  })
}

/// True for a scalar FHIR primitive (not an object, array, or empty).
fn is_primitive(v: FhirValue) -> Bool {
  case v {
    value.Object(_) | value.Array(_) | value.Empty -> False
    _ -> True
  }
}

/// Current wall-clock time as a FHIRPath Time string, derived from `now()`
/// by dropping the date and timezone.
fn time_of_day() -> String {
  let now = ffi_now()
  case string.split(now, "T") {
    [_date, rest] ->
      // strip a trailing timezone (Z or +/-hh:mm)
      case string.split_once(rest, "+") {
        Ok(#(t, _)) -> t
        Error(_) ->
          case string.split_once(rest, "Z") {
            Ok(#(t, _)) -> t
            Error(_) -> rest
          }
      }
    _ -> now
  }
}

/// Evaluate an expression and realise model-typed primitives in the result,
/// so equality-based set operations compare it consistently with a
/// materialised focus.
fn eval_materialized(
  expr: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  case evaluate(expr, context) {
    Ok(collection) -> Ok(list.map(collection, value.materialize))
    Error(e) -> Error(e)
  }
}

/// `coalesce(a, b, ...)`: return the first argument that evaluates to a
/// non-empty collection; empty if none do.
fn coalesce_args(
  args: List(ast.Expression),
  context: EvaluationContext,
) -> EvaluatorResult {
  case args {
    [] -> Ok([])
    [arg, ..rest] ->
      case evaluate(arg, context) {
        Ok([]) -> coalesce_args(rest, context)
        Ok(collection) -> Ok(collection)
        Error(e) -> Error(e)
      }
  }
}

/// `replace(pattern, substitution)`. An empty pattern surrounds every
/// character with the substitution (e.g. `'abc'.replace('','x')` -> `xaxbxcx`),
/// matching the FHIRPath spec rather than stdlib's no-op on empty search.
fn fhir_replace(s: String, pattern: String, sub: String) -> String {
  case pattern {
    "" -> sub <> string.join(string.to_graphemes(s), sub) <> sub
    _ -> string.replace(s, pattern, sub)
  }
}

/// HTML/JSON string escaping for `escape(kind)`.
fn escape_str(s: String, kind: String) -> String {
  case kind {
    "html" ->
      s
      |> string.replace("&", "&amp;")
      |> string.replace("<", "&lt;")
      |> string.replace(">", "&gt;")
      |> string.replace("\"", "&quot;")
    "json" ->
      s
      |> string.replace("\\", "\\\\")
      |> string.replace("\"", "\\\"")
    _ -> s
  }
}

/// Inverse of `escape_str`, for `unescape(kind)`.
fn unescape_str(s: String, kind: String) -> String {
  case kind {
    "html" ->
      s
      |> string.replace("&lt;", "<")
      |> string.replace("&gt;", ">")
      |> string.replace("&quot;", "\"")
      |> string.replace("&amp;", "&")
    "json" ->
      s
      |> string.replace("\\\"", "\"")
      |> string.replace("\\\\", "\\")
    _ -> s
  }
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

// --- conversion helpers ---

/// Apply a converter to the single focus item; empty focus (or a value that
/// does not convert) yields empty.
fn convert_one(
  focus: Collection,
  convert: fn(FhirValue) -> Result(FhirValue, Nil),
) -> EvaluatorResult {
  case focus {
    [] -> Ok([])
    [v] ->
      case convert(v) {
        Ok(out) -> Ok([out])
        Error(_) -> Ok([])
      }
    _ ->
      Error(error.type_error(
        "conversion requires a single value",
        "function call",
      ))
  }
}

/// `convertsToX()`: Boolean whether the single focus item would convert.
fn converts_to(
  focus: Collection,
  convert: fn(FhirValue) -> Result(FhirValue, Nil),
) -> EvaluatorResult {
  case focus {
    [] -> Ok([])
    [v] -> Ok([value.Boolean(convert(v) |> result.is_ok)])
    _ ->
      Error(error.type_error(
        "conversion requires a single value",
        "function call",
      ))
  }
}

fn to_integer(v: FhirValue) -> Result(FhirValue, Nil) {
  case v {
    value.Integer(_) -> Ok(v)
    value.Boolean(b) ->
      Ok(
        value.Integer(case b {
          True -> 1
          False -> 0
        }),
      )
    value.String(s) ->
      case int.parse(s) {
        Ok(n) -> Ok(value.Integer(n))
        Error(_) -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

fn to_decimal(v: FhirValue) -> Result(FhirValue, Nil) {
  case v {
    value.Decimal(_) -> Ok(v)
    value.Integer(i) -> Ok(value.Decimal(int.to_float(i)))
    value.Boolean(b) ->
      Ok(
        value.Decimal(case b {
          True -> 1.0
          False -> 0.0
        }),
      )
    value.String(s) ->
      case float.parse(s) {
        Ok(f) -> Ok(value.Decimal(f))
        Error(_) ->
          case int.parse(s) {
            Ok(n) -> Ok(value.Decimal(int.to_float(n)))
            Error(_) -> Error(Nil)
          }
      }
    _ -> Error(Nil)
  }
}

fn to_string_value(v: FhirValue) -> Result(FhirValue, Nil) {
  case v {
    value.String(_) -> Ok(v)
    value.Integer(i) -> Ok(value.String(int.to_string(i)))
    value.Decimal(f) -> Ok(value.String(float.to_string(f)))
    value.Boolean(b) ->
      Ok(
        value.String(case b {
          True -> "true"
          False -> "false"
        }),
      )
    value.Date(s) | value.DateTime(s) | value.Time(s) -> Ok(value.String(s))
    _ -> Error(Nil)
  }
}

fn to_quantity(v: FhirValue) -> Result(FhirValue, Nil) {
  case v {
    value.Quantity(_, _) -> Ok(v)
    value.Integer(i) -> Ok(value.Quantity(int.to_float(i), "1"))
    value.Decimal(f) -> Ok(value.Quantity(f, "1"))
    value.Boolean(b) ->
      Ok(value.Quantity(
        case b {
          True -> 1.0
          False -> 0.0
        },
        "1",
      ))
    value.String(s) -> parse_quantity_string(s)
    _ -> Error(Nil)
  }
}

/// Parse `"5"`, `"5 mg"` or `"5 'mg'"` into a Quantity (unitless -> "1").
fn parse_quantity_string(s: String) -> Result(FhirValue, Nil) {
  case string.split_once(string.trim(s), " ") {
    Error(_) ->
      case parse_number(s) {
        Ok(n) -> Ok(value.Quantity(n, "1"))
        Error(_) -> Error(Nil)
      }
    Ok(#(num, rest)) ->
      case parse_number(num) {
        Ok(n) -> Ok(value.Quantity(n, strip_quotes(string.trim(rest))))
        Error(_) -> Error(Nil)
      }
  }
}

fn parse_number(s: String) -> Result(Float, Nil) {
  case int.parse(s) {
    Ok(n) -> Ok(int.to_float(n))
    Error(_) -> float.parse(s)
  }
}

fn strip_quotes(u: String) -> String {
  case string.starts_with(u, "'") && string.ends_with(u, "'") {
    True -> string.slice(u, 1, string.length(u) - 2)
    False -> u
  }
}

fn to_boolean(v: FhirValue) -> Result(FhirValue, Nil) {
  case v {
    value.Boolean(_) -> Ok(v)
    value.Integer(1) -> Ok(value.Boolean(True))
    value.Integer(0) -> Ok(value.Boolean(False))
    value.String(s) ->
      case string.lowercase(s) {
        "true" | "t" | "yes" | "y" | "1" -> Ok(value.Boolean(True))
        "false" | "f" | "no" | "n" | "0" -> Ok(value.Boolean(False))
        _ -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

fn is_true(v: FhirValue) -> Bool {
  v == value.Boolean(True)
}

fn is_false(v: FhirValue) -> Bool {
  v == value.Boolean(False)
}

/// iif(condition, then [, else]): if condition is a single true, evaluate the
/// then-branch; otherwise the else-branch (or empty).
fn iif(
  cond: ast.Expression,
  then_expr: ast.Expression,
  else_expr: option.Option(ast.Expression),
  context: EvaluationContext,
) -> EvaluatorResult {
  case evaluate(cond, context) {
    Ok([value.Boolean(True)]) -> evaluate(then_expr, context)
    Ok(_) ->
      case else_expr {
        option.Some(e) -> evaluate(e, context)
        option.None -> Ok([])
      }
    Error(e) -> Error(e)
  }
}

// --- string function helpers ---

/// Apply `f` to the focus as a single string; empty focus yields empty.
fn on_string(
  focus: Collection,
  f: fn(String) -> Collection,
) -> EvaluatorResult {
  case focus {
    [] -> Ok([])
    [value.String(s)] -> Ok(f(s))
    _ ->
      Error(error.type_error(
        "string function requires a single string",
        "function call",
      ))
  }
}

/// String predicate `focus.fn(arg)` where both are strings, result Boolean.
fn string_pred(
  focus: Collection,
  arg: ast.Expression,
  context: EvaluationContext,
  pred: fn(String, String) -> Bool,
) -> EvaluatorResult {
  string_with_arg(focus, arg, context, fn(s, a) { [value.Boolean(pred(s, a))] })
}

fn string_with_arg(
  focus: Collection,
  arg: ast.Expression,
  context: EvaluationContext,
  f: fn(String, String) -> Collection,
) -> EvaluatorResult {
  case focus {
    [] -> Ok([])
    [value.String(s)] ->
      case eval_single_string(arg, context) {
        Ok(option.Some(a)) -> Ok(f(s, a))
        Ok(option.None) -> Ok([])
        Error(e) -> Error(e)
      }
    _ ->
      Error(error.type_error(
        "string function requires a single string",
        "function call",
      ))
  }
}

fn string_with_two(
  focus: Collection,
  a1: ast.Expression,
  a2: ast.Expression,
  context: EvaluationContext,
  f: fn(String, String, String) -> Collection,
) -> EvaluatorResult {
  case focus {
    [] -> Ok([])
    [value.String(s)] ->
      case eval_single_string(a1, context), eval_single_string(a2, context) {
        Ok(option.Some(x)), Ok(option.Some(y)) -> Ok(f(s, x, y))
        Ok(_), Ok(_) -> Ok([])
        Error(e), _ -> Error(e)
        _, Error(e) -> Error(e)
      }
    _ ->
      Error(error.type_error(
        "string function requires a single string",
        "function call",
      ))
  }
}

fn string_with_int(
  focus: Collection,
  arg: ast.Expression,
  context: EvaluationContext,
  f: fn(String, Int) -> Collection,
) -> EvaluatorResult {
  case focus {
    [] -> Ok([])
    [value.String(s)] ->
      case eval_single_int(arg, context) {
        Ok(option.Some(n)) -> Ok(f(s, n))
        Ok(option.None) -> Ok([])
        Error(e) -> Error(e)
      }
    _ ->
      Error(error.type_error(
        "string function requires a single string",
        "function call",
      ))
  }
}

fn string_with_two_ints(
  focus: Collection,
  a1: ast.Expression,
  a2: ast.Expression,
  context: EvaluationContext,
  f: fn(String, Int, Int) -> Collection,
) -> EvaluatorResult {
  case focus {
    [] -> Ok([])
    [value.String(s)] ->
      case eval_single_int(a1, context), eval_single_int(a2, context) {
        Ok(option.Some(x)), Ok(option.Some(y)) -> Ok(f(s, x, y))
        Ok(_), Ok(_) -> Ok([])
        Error(e), _ -> Error(e)
        _, Error(e) -> Error(e)
      }
    _ ->
      Error(error.type_error(
        "string function requires a single string",
        "function call",
      ))
  }
}

/// FHIRPath substring(start, length): empty if start is out of range; clamps
/// length to the end of the string.
fn substring(s: String, start: Int, length: Int) -> Collection {
  let size = string.length(s)
  case start < 0 || start >= size || length <= 0 {
    True -> []
    False -> [value.String(string.slice(s, start, length))]
  }
}

fn index_of(s: String, sub: String) -> Int {
  case sub {
    "" -> 0
    _ ->
      case string.split_once(s, sub) {
        Ok(#(before, _)) -> string.length(before)
        Error(_) -> -1
      }
  }
}

@external(erlang, "fhirpath_ffi", "regex_match")
fn regex_match(subject: String, pattern: String) -> Bool

@external(erlang, "fhirpath_ffi", "regex_match_full")
fn regex_match_full(subject: String, pattern: String) -> Bool

@external(erlang, "fhirpath_ffi", "regex_replace")
fn regex_replace(
  subject: String,
  pattern: String,
  replacement: String,
) -> String

@external(erlang, "fhirpath_ffi", "math_ln")
fn ffi_ln(x: Float) -> Result(Float, Nil)

@external(erlang, "fhirpath_ffi", "math_exp")
fn ffi_exp(x: Float) -> Result(Float, Nil)

@external(erlang, "fhirpath_ffi", "math_log")
fn ffi_log(x: Float, base: Float) -> Result(Float, Nil)

@external(erlang, "fhirpath_ffi", "encode")
fn ffi_encode(input: String, encoding: String) -> Result(String, Nil)

@external(erlang, "fhirpath_ffi", "decode")
fn ffi_decode(input: String, encoding: String) -> Result(String, Nil)

@external(erlang, "fhirpath_ffi", "today")
fn ffi_today() -> String

@external(erlang, "fhirpath_ffi", "now")
fn ffi_now() -> String

/// Join the string items of a focus collection with a separator.
fn join_focus(focus: Collection, sep: String) -> EvaluatorResult {
  let parts =
    list.filter_map(focus, fn(v) {
      case v {
        value.String(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })
  Ok([value.String(string.join(parts, sep))])
}

fn last_index_of(s: String, sub: String) -> Int {
  case sub {
    "" -> string.length(s)
    _ ->
      case string.split(s, sub) {
        [_] -> -1
        parts ->
          case list.last(parts) {
            Ok(tail) ->
              string.length(s) - string.length(tail) - string.length(sub)
            Error(_) -> -1
          }
      }
  }
}

/// Apply an FFI math function that may fail (domain error) to the numeric focus.
fn float_result(
  focus: Collection,
  f: fn(Float) -> Result(Float, Nil),
) -> EvaluatorResult {
  case as_float(focus) {
    Ok(option.Some(x)) ->
      case f(x) {
        Ok(r) -> Ok([value.Decimal(r)])
        Error(_) -> Ok([])
      }
    Ok(option.None) -> Ok([])
    Error(e) -> Error(e)
  }
}

/// Function-form `is`/`as`: the type name is the argument expression (an
/// identifier like `String` or a dotted `System.String`).
fn type_fn(
  focus: Collection,
  type_expr: ast.Expression,
  context: EvaluationContext,
  build: fn(Bool, FhirValue) -> Collection,
) -> EvaluatorResult {
  case focus {
    [] -> Ok([])
    [v] ->
      Ok(build(
        type_matches(type_name_of(type_expr), v, context.get_model(context)),
        v,
      ))
    _ ->
      Error(error.type_error(
        "type function requires a single item",
        "function call",
      ))
  }
}

fn type_name_of(expr: ast.Expression) -> String {
  case expr {
    ast.Identifier(n) -> n
    ast.PathExpression(base, n) -> type_name_of(base) <> "." <> n
    _ -> ""
  }
}

// --- environment variables ---

@external(erlang, "fhirpath_ffi", "put_var")
fn ffi_put_var(name: String, value: Collection) -> Nil

@external(erlang, "fhirpath_ffi", "get_var")
fn ffi_get_var(name: String) -> Result(Collection, Nil)

@external(erlang, "fhirpath_ffi", "clear_vars")
fn clear_vars() -> Nil

fn evaluate_variable(
  name: String,
  context: EvaluationContext,
) -> EvaluatorResult {
  case name {
    // Iteration variables. `$this` falls back to the current focus when no
    // iteration is active (e.g. a top-level `$this`).
    "$this" ->
      case context.get_this(context) {
        option.Some(v) -> Ok([v])
        option.None -> Ok([context.get_current(context)])
      }
    "$index" ->
      case context.get_index(context) {
        option.Some(i) -> Ok([value.Integer(i)])
        option.None -> Ok([])
      }
    "$total" ->
      case context.get_total(context) {
        option.Some(v) -> Ok([v])
        option.None -> Ok([])
      }
    "context" -> Ok([context.get_current(context)])
    "resource" | "rootResource" -> Ok([context.get_root(context)])
    "ucum" -> Ok([value.String("http://unitsofmeasure.org")])
    "sct" -> Ok([value.String("http://snomed.info/sct")])
    "loinc" -> Ok([value.String("http://loinc.org")])
    _ ->
      case ffi_get_var(name) {
        Ok(collection) -> Ok(collection)
        Error(_) ->
          case context.get_variable(context, name) {
            Ok(v) -> Ok([v])
            Error(_) -> Error(error.unknown_variable(name))
          }
      }
  }
}

/// defineVariable(name, valueExpr): bind a variable (visible to the rest of the
/// expression) and pass the focus through unchanged.
fn define_variable(
  focus: Collection,
  name_expr: ast.Expression,
  value_expr: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  case eval_single_string(name_expr, context) {
    Ok(option.Some(name)) ->
      case evaluate(value_expr, context) {
        Ok(value_collection) -> {
          let _ = ffi_put_var(name, value_collection)
          Ok(focus)
        }
        Error(e) -> Error(e)
      }
    Ok(option.None) -> Ok(focus)
    Error(e) -> Error(e)
  }
}

// --- reflection: type() ---

fn type_info(v: FhirValue) -> FhirValue {
  let #(ns, name) = case v {
    // A tagged value reports its declared FHIR type.
    value.Typed(_, t) -> #(t.namespace, t.name)
    value.Boolean(_) -> #("System", "Boolean")
    value.Integer(_) -> #("System", "Integer")
    value.Decimal(_) -> #("System", "Decimal")
    value.String(_) -> #("System", "String")
    value.Date(_) -> #("System", "Date")
    value.DateTime(_) -> #("System", "DateTime")
    value.Time(_) -> #("System", "Time")
    value.Quantity(_, _) -> #("System", "Quantity")
    value.Object(props) ->
      case dict.get(props, "resourceType") {
        Ok(value.String(rt)) -> #("FHIR", rt)
        _ -> #("System", "Object")
      }
    _ -> #("System", "Object")
  }
  value.Object(
    dict.from_list([
      #("namespace", value.String(ns)),
      #("name", value.String(name)),
    ]),
  )
}

// --- date/time conversions ---

fn to_date(v: FhirValue) -> Result(FhirValue, Nil) {
  case v {
    value.Date(_) -> Ok(v)
    value.DateTime(s) -> Ok(value.Date(before_t(s)))
    value.String(s) ->
      case regex_match_full(s, "[0-9]{4}(-[0-9]{2}(-[0-9]{2})?)?") {
        True -> Ok(value.Date(s))
        False -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

fn to_datetime(v: FhirValue) -> Result(FhirValue, Nil) {
  case v {
    value.DateTime(_) -> Ok(v)
    value.Date(s) -> Ok(value.DateTime(s))
    value.String(s) ->
      case
        regex_match_full(
          s,
          "[0-9]{4}(-[0-9]{2}(-[0-9]{2}(T[0-9]{2}(:[0-9]{2}(:[0-9]{2}(\\.[0-9]+)?)?)?(Z|[+-][0-9]{2}:[0-9]{2})?)?)?)?",
        )
      {
        True -> Ok(value.DateTime(s))
        False -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

fn to_time(v: FhirValue) -> Result(FhirValue, Nil) {
  case v {
    value.Time(_) -> Ok(v)
    value.String(s) ->
      case regex_match_full(s, "[0-9]{2}(:[0-9]{2}(:[0-9]{2}(\\.[0-9]+)?)?)?") {
        True -> Ok(value.Time(s))
        False -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

fn before_t(s: String) -> String {
  case string.split_once(s, "T") {
    Ok(#(d, _)) -> d
    Error(_) -> s
  }
}

// --- sorting ---

fn sort_by(
  focus: Collection,
  key_expr: ast.Expression,
  context: EvaluationContext,
) -> EvaluatorResult {
  let keyed =
    list.index_map(focus, fn(item, index) {
      let key = case evaluate(key_expr, item_context(context, item, index)) {
        Ok([k, ..]) -> k
        _ -> value.Empty
      }
      #(key, item)
    })
  keyed
  |> list.sort(fn(a, b) { fhir_compare(a.0, b.0) })
  |> list.map(fn(pair) { pair.1 })
  |> Ok
}

fn fhir_compare(a: FhirValue, b: FhirValue) -> order.Order {
  case a, b {
    value.Integer(x), value.Integer(y) -> int.compare(x, y)
    value.Decimal(x), value.Decimal(y) -> float.compare(x, y)
    value.Integer(x), value.Decimal(y) -> float.compare(int.to_float(x), y)
    value.Decimal(x), value.Integer(y) -> float.compare(x, int.to_float(y))
    value.String(x), value.String(y) -> string.compare(x, y)
    value.Date(x), value.Date(y)
    | value.DateTime(x), value.DateTime(y)
    | value.Time(x), value.Time(y)
    -> string.compare(x, y)
    _, _ -> order.Eq
  }
}

// --- date/time components ---

/// Extract an integer component from each temporal item in the focus; items
/// that are not temporal, or lack the component, are dropped.
fn temporal_component(
  focus: Collection,
  get: fn(Temporal) -> option.Option(Int),
) -> EvaluatorResult {
  Ok(
    list.filter_map(focus, fn(v) {
      case datetime.parse(v) {
        Ok(t) -> option.to_result(get(t) |> option.map(value.Integer), Nil)
        Error(_) -> Error(Nil)
      }
    }),
  )
}

// --- tree navigation ---

/// Immediate child nodes of every focus item (object property values and array
/// elements, flattened).
fn children_of(focus: Collection) -> Collection {
  list.flat_map(focus, node_children)
}

fn node_children(v: FhirValue) -> Collection {
  case v {
    value.Object(props) -> list.flat_map(dict.values(props), spread_value)
    value.Array(items) -> items
    _ -> []
  }
}

fn spread_value(v: FhirValue) -> Collection {
  case v {
    value.Array(items) -> items
    other -> [other]
  }
}

fn descendants_of(focus: Collection) -> Collection {
  let ch = children_of(focus)
  case ch {
    [] -> []
    _ -> list.append(ch, descendants_of(ch))
  }
}

// --- math function helpers ---

fn on_number(
  focus: Collection,
  fi: fn(Int) -> FhirValue,
  ff: fn(Float) -> FhirValue,
) -> EvaluatorResult {
  case focus {
    [] -> Ok([])
    [value.Integer(i)] -> Ok([fi(i)])
    [value.Decimal(f)] -> Ok([ff(f)])
    _ ->
      Error(error.type_error(
        "math function requires a single number",
        "function call",
      ))
  }
}

fn on_float(focus: Collection, f: fn(Float) -> Collection) -> EvaluatorResult {
  case as_float(focus) {
    Ok(option.Some(x)) -> Ok(f(x))
    Ok(option.None) -> Ok([])
    Error(e) -> Error(e)
  }
}

fn as_float(
  focus: Collection,
) -> Result(option.Option(Float), EvaluationError) {
  case focus {
    [] -> Ok(option.None)
    [value.Integer(i)] -> Ok(option.Some(int.to_float(i)))
    [value.Decimal(f)] -> Ok(option.Some(f))
    _ ->
      Error(error.type_error(
        "math function requires a single number",
        "function call",
      ))
  }
}

/// round(precision): round to `precision` decimal places, returning a Decimal.
fn math_round(
  focus: Collection,
  precision: Int,
  _context: EvaluationContext,
) -> EvaluatorResult {
  case as_float(focus) {
    Ok(option.Some(x)) -> {
      let factor = pow10(precision)
      Ok([value.Decimal(int.to_float(float.round(x *. factor)) /. factor)])
    }
    Ok(option.None) -> Ok([])
    Error(e) -> Error(e)
  }
}

fn pow10(n: Int) -> Float {
  case float.power(10.0, int.to_float(n)) {
    Ok(v) -> v
    Error(_) -> 1.0
  }
}

// --- single-value argument evaluation ---

fn eval_single_string(
  arg: ast.Expression,
  context: EvaluationContext,
) -> Result(option.Option(String), EvaluationError) {
  case evaluate(arg, context) {
    Ok([]) -> Ok(option.None)
    Ok([value.String(s)]) -> Ok(option.Some(s))
    Ok(_) ->
      Error(error.type_error("expected a single string", "function call"))
    Error(e) -> Error(e)
  }
}

fn eval_single_int(
  arg: ast.Expression,
  context: EvaluationContext,
) -> Result(option.Option(Int), EvaluationError) {
  case evaluate(arg, context) {
    Ok([]) -> Ok(option.None)
    Ok([value.Integer(n)]) -> Ok(option.Some(n))
    Ok(_) ->
      Error(error.type_error("expected a single integer", "function call"))
    Error(e) -> Error(e)
  }
}

fn eval_single_float(
  arg: ast.Expression,
  context: EvaluationContext,
) -> Result(option.Option(Float), EvaluationError) {
  case evaluate(arg, context) {
    Ok([]) -> Ok(option.None)
    Ok([value.Integer(n)]) -> Ok(option.Some(int.to_float(n)))
    Ok([value.Decimal(f)]) -> Ok(option.Some(f))
    Ok(_) ->
      Error(error.type_error("expected a single number", "function call"))
    Error(e) -> Error(e)
  }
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
// `x is Type`: Boolean whether the single item is of the named type; empty
// operand yields empty.
fn evaluate_type_check(
  _op: String,
  expr: ast.Expression,
  type_name: String,
  context: EvaluationContext,
) -> EvaluatorResult {
  case evaluate(expr, context) {
    Ok([]) -> Ok([])
    Ok([v]) ->
      Ok([value.Boolean(type_matches(type_name, v, context.get_model(context)))])
    Ok(_) ->
      Error(error.type_error("'is' requires a single item", "type operation"))
    Error(e) -> Error(e)
  }
}

// `x as Type`: the item if it is of the named type, otherwise empty.
fn evaluate_type_cast(
  _op: String,
  expr: ast.Expression,
  type_name: String,
  context: EvaluationContext,
) -> EvaluatorResult {
  case evaluate(expr, context) {
    Ok([]) -> Ok([])
    Ok([v]) ->
      case type_matches(type_name, v, context.get_model(context)) {
        True -> Ok([v])
        False -> Ok([])
      }
    Ok(_) ->
      Error(error.type_error("'as' requires a single item", "type operation"))
    Error(e) -> Error(e)
  }
}

/// Match a FHIRPath type specifier against a value's type, ignoring any
/// `System.`/`FHIR.` namespace and case (so `Integer`, `integer` and
/// `System.Integer` all match an Integer). A value carrying a declared FHIR
/// type is matched against that type (exact name, or a supertype via the
/// model provider's subtype relation); otherwise the structural type is used.
fn type_matches(
  type_name: String,
  v: FhirValue,
  model: model.ModelProvider,
) -> Bool {
  let bare = strip_namespace(type_name)
  let wanted = string.lowercase(bare)
  case value.type_of(v) {
    option.Some(t) ->
      string.lowercase(t.name) == wanted || model.is_derived_from(t.name, bare)
    option.None -> value_type_name(value.untag(v)) == wanted
  }
}

fn strip_namespace(type_name: String) -> String {
  case string.split_once(type_name, ".") {
    Ok(#(_ns, name)) -> name
    Error(_) -> type_name
  }
}

fn value_type_name(v: FhirValue) -> String {
  case v {
    value.Boolean(_) -> "boolean"
    value.String(_) -> "string"
    value.Integer(_) -> "integer"
    value.Decimal(_) -> "decimal"
    value.Date(_) -> "date"
    value.DateTime(_) -> "datetime"
    value.Time(_) -> "time"
    value.Quantity(_, _) -> "quantity"
    value.Object(props) ->
      case dict.get(props, "resourceType") {
        Ok(value.String(rt)) -> string.lowercase(rt)
        _ -> "object"
      }
    value.Array(_) -> "array"
    value.Null -> "null"
    value.Empty -> "empty"
    value.Typed(inner, _) -> value_type_name(inner)
  }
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
