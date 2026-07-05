//// FHIRPath binary and unary operators, as pure functions over already-evaluated
//// operand collections.
////
//// Semantics follow the FHIRPath spec:
//// - Arithmetic/comparison operate on singletons; an empty operand yields empty.
//// - `+` also concatenates two strings.
//// - `/` returns a Decimal; division/modulo by zero yields empty (not an error).
//// - Equality (`=`/`!=`) compares collections element-wise; an empty operand
////   yields empty. Integer and Decimal compare equal by value (`1 = 1.0`).
//// - Boolean `and`/`or`/`xor`/`implies` use three-valued logic with empty.
//// - `in` / `contains` test membership.

import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order.{type Order, Eq, Gt, Lt}
import gleam/string
import reef_fhirpath/datetime
import reef_fhirpath/error.{type EvaluationError}
import reef_fhirpath/value.{type Collection, type FhirValue}
import reef_ucum as ucum

/// Apply a binary operator (identified by the evaluator's op tag) to two
/// already-evaluated operand collections.
pub fn apply_binary(
  op: String,
  left: Collection,
  right: Collection,
) -> Result(Collection, EvaluationError) {
  // Realise model-typed primitives (a FHIR `date`/`decimal` stored as a String)
  // into their structural form so value-semantic operators see real Dates and
  // numbers. Untagged values are unaffected.
  let left = list.map(left, value.materialize)
  let right = list.map(right, value.materialize)
  case op {
    "add" -> arithmetic(left, right, op)
    "subtract" -> arithmetic(left, right, op)
    "multiply" -> arithmetic(left, right, op)
    "divide" -> arithmetic(left, right, op)
    "int_divide" -> arithmetic(left, right, op)
    "mod" -> arithmetic(left, right, op)

    "equal" -> equality(left, right, True)
    "not_equal" -> equality(left, right, False)

    "equivalent" -> Ok([value.Boolean(equivalent(left, right))])
    "not_equivalent" -> Ok([value.Boolean(!equivalent(left, right))])

    "less_than" -> comparison(left, right, op)
    "less_or_equal" -> comparison(left, right, op)
    "greater_than" -> comparison(left, right, op)
    "greater_or_equal" -> comparison(left, right, op)

    "and" -> logical(left, right, op)
    "or" -> logical(left, right, op)
    "xor" -> logical(left, right, op)
    "implies" -> logical(left, right, op)

    "concat" ->
      Ok([value.String(as_concat_string(left) <> as_concat_string(right))])

    "union" -> Ok(union(left, right))

    "in" -> membership(left, right)
    "contains" -> membership(right, left)

    _ ->
      Error(error.runtime_error(
        "Unknown binary operator: " <> op,
        "binary operation",
      ))
  }
}

/// Apply a unary operator to an already-evaluated operand collection.
pub fn apply_unary(
  op: String,
  operand: Collection,
) -> Result(Collection, EvaluationError) {
  case op {
    "plus" -> unary_numeric(operand, num_to_value)
    "minus" -> unary_numeric(operand, negate)
    "not" ->
      case as_singleton(operand) {
        Ok(None) -> Ok([])
        Ok(Some(value.Boolean(b))) -> Ok([value.Boolean(!b)])
        Ok(Some(_)) ->
          Error(error.type_error(
            "Operator 'not' requires a Boolean",
            "unary operation",
          ))
        Error(e) -> Error(e)
      }
    _ ->
      Error(error.runtime_error(
        "Unknown unary operator: " <> op,
        "unary operation",
      ))
  }
}

// --- singleton handling ---

fn as_singleton(c: Collection) -> Result(Option(FhirValue), EvaluationError) {
  case c {
    [] -> Ok(None)
    [x] -> Ok(Some(x))
    _ ->
      Error(error.type_error(
        "Operator requires a single value but got a collection",
        "binary operation",
      ))
  }
}

// --- arithmetic ---

type Num {
  NInt(Int)
  NFloat(Float)
}

fn to_num(v: FhirValue) -> Result(Num, Nil) {
  case v {
    value.Integer(i) -> Ok(NInt(i))
    value.Decimal(f) -> Ok(NFloat(f))
    _ -> Error(Nil)
  }
}

fn floats(a: Num, b: Num) -> #(Float, Float) {
  #(to_float(a), to_float(b))
}

fn to_float(n: Num) -> Float {
  case n {
    NInt(i) -> int.to_float(i)
    NFloat(f) -> f
  }
}

fn num_to_value(n: Num) -> FhirValue {
  case n {
    NInt(i) -> value.Integer(i)
    NFloat(f) -> value.Decimal(f)
  }
}

fn negate(n: Num) -> FhirValue {
  case n {
    NInt(i) -> value.Integer(-i)
    NFloat(f) -> value.Decimal(0.0 -. f)
  }
}

fn arithmetic(
  left: Collection,
  right: Collection,
  op: String,
) -> Result(Collection, EvaluationError) {
  case as_singleton(left), as_singleton(right) {
    Ok(Some(lv)), Ok(Some(rv)) -> arith_values(lv, rv, op)
    Ok(_), Ok(_) -> Ok([])
    Error(e), _ -> Error(e)
    _, Error(e) -> Error(e)
  }
}

fn arith_values(
  lv: FhirValue,
  rv: FhirValue,
  op: String,
) -> Result(Collection, EvaluationError) {
  case lv {
    // Temporal +/- a duration quantity.
    value.Date(_) | value.DateTime(_) | value.Time(_) ->
      case rv, op {
        value.Quantity(amt, unit), "add" -> temporal_arith(lv, amt, unit)
        value.Quantity(amt, unit), "subtract" ->
          temporal_arith(lv, 0.0 -. amt, unit)
        _, _ -> arith_error()
      }
    _ ->
      case lv, rv, op {
        value.String(a), value.String(b), "add" -> Ok([value.String(a <> b)])
        _, _, _ ->
          case to_num(lv), to_num(rv) {
            Ok(a), Ok(b) -> numeric(a, b, op)
            _, _ -> arith_error()
          }
      }
  }
}

fn arith_error() -> Result(Collection, EvaluationError) {
  Error(error.type_error(
    "Arithmetic requires numeric operands",
    "binary operation",
  ))
}

/// Temporal +/- duration: empty when the unit is not a duration.
fn temporal_arith(
  lv: FhirValue,
  amount: Float,
  unit: String,
) -> Result(Collection, EvaluationError) {
  case datetime.add_duration(lv, amount, unit) {
    Ok(result) -> Ok([result])
    Error(_) -> Ok([])
  }
}

fn numeric(a: Num, b: Num, op: String) -> Result(Collection, EvaluationError) {
  case op {
    "add" -> int_or_float(a, b, fn(x, y) { x + y }, fn(x, y) { x +. y })
    "subtract" -> int_or_float(a, b, fn(x, y) { x - y }, fn(x, y) { x -. y })
    "multiply" -> int_or_float(a, b, fn(x, y) { x * y }, fn(x, y) { x *. y })
    "divide" -> {
      let #(x, y) = floats(a, b)
      case y == 0.0 {
        True -> Ok([])
        False -> Ok([value.Decimal(x /. y)])
      }
    }
    "int_divide" ->
      case a, b {
        NInt(x), NInt(y) ->
          case y == 0 {
            True -> Ok([])
            False -> Ok([value.Integer(x / y)])
          }
        _, _ -> {
          let #(x, y) = floats(a, b)
          case y == 0.0 {
            True -> Ok([])
            False -> Ok([value.Integer(float.truncate(x /. y))])
          }
        }
      }
    "mod" ->
      case a, b {
        NInt(x), NInt(y) ->
          case y == 0 {
            True -> Ok([])
            False -> Ok([value.Integer(x % y)])
          }
        _, _ -> {
          let #(x, y) = floats(a, b)
          case y == 0.0 {
            True -> Ok([])
            False -> Ok([value.Decimal(float_mod(x, y))])
          }
        }
      }
    _ ->
      Error(error.runtime_error(
        "Unknown arithmetic operator: " <> op,
        "binary operation",
      ))
  }
}

fn int_or_float(
  a: Num,
  b: Num,
  fi: fn(Int, Int) -> Int,
  ff: fn(Float, Float) -> Float,
) -> Result(Collection, EvaluationError) {
  case a, b {
    NInt(x), NInt(y) -> Ok([value.Integer(fi(x, y))])
    _, _ -> {
      let #(x, y) = floats(a, b)
      Ok([value.Decimal(ff(x, y))])
    }
  }
}

fn float_mod(x: Float, y: Float) -> Float {
  x -. int.to_float(float.truncate(x /. y)) *. y
}

fn unary_numeric(
  operand: Collection,
  f: fn(Num) -> FhirValue,
) -> Result(Collection, EvaluationError) {
  case as_singleton(operand) {
    Ok(None) -> Ok([])
    Ok(Some(v)) ->
      case to_num(v) {
        Ok(n) -> Ok([f(n)])
        Error(_) ->
          Error(error.type_error(
            "Unary +/- requires a numeric operand",
            "unary operation",
          ))
      }
    Error(e) -> Error(e)
  }
}

// --- comparison ---

fn comparison(
  left: Collection,
  right: Collection,
  op: String,
) -> Result(Collection, EvaluationError) {
  case as_singleton(left), as_singleton(right) {
    Ok(Some(value.Quantity(av, au))), Ok(Some(value.Quantity(bv, bu))) ->
      case quantity_compare(av, au, bv, bu) {
        Some(ord) -> Ok([value.Boolean(order_matches(ord, op))])
        None -> Ok([])
      }
    Ok(Some(lv)), Ok(Some(rv)) ->
      // Temporal values compare with precision semantics (indeterminate -> empty).
      case datetime.compare(lv, rv) {
        Ok(Some(ord)) -> Ok([value.Boolean(order_matches(ord, op))])
        Ok(None) -> Ok([])
        Error(_) ->
          case compare_values(lv, rv) {
            Ok(ord) -> Ok([value.Boolean(order_matches(ord, op))])
            Error(e) -> Error(e)
          }
      }
    Ok(_), Ok(_) -> Ok([])
    Error(e), _ -> Error(e)
    _, Error(e) -> Error(e)
  }
}

fn order_matches(ord: Order, op: String) -> Bool {
  case op, ord {
    "less_than", Lt -> True
    "less_or_equal", Lt -> True
    "less_or_equal", Eq -> True
    "greater_than", Gt -> True
    "greater_or_equal", Gt -> True
    "greater_or_equal", Eq -> True
    _, _ -> False
  }
}

fn compare_values(
  a: FhirValue,
  b: FhirValue,
) -> Result(Order, EvaluationError) {
  case to_num(a), to_num(b) {
    Ok(na), Ok(nb) -> Ok(float.compare(to_float(na), to_float(nb)))
    _, _ ->
      // Strings and ISO 8601 date/times compare lexicographically (which matches
      // chronological order at equal precision), and a FHIR primitive stored as
      // a String compares against a Date/DateTime the same way.
      case comparable_string(a), comparable_string(b) {
        Ok(x), Ok(y) -> Ok(string_compare(x, y))
        _, _ ->
          Error(error.type_error(
            "Operands are not comparable",
            "binary operation",
          ))
      }
  }
}

fn comparable_string(v: FhirValue) -> Result(String, Nil) {
  case v {
    value.String(s) | value.Date(s) | value.DateTime(s) | value.Time(s) -> Ok(s)
    _ -> Error(Nil)
  }
}

fn string_compare(a: String, b: String) -> Order {
  case a == b {
    True -> Eq
    False ->
      case string_less_than(a, b) {
        True -> Lt
        False -> Gt
      }
  }
}

@external(erlang, "erlang", "<")
fn string_less_than(a: String, b: String) -> Bool

// --- quantities ---

/// Compare two quantities. Time units are converted to seconds; otherwise units
/// must match after normalization, else the result is indeterminate (empty).
/// Full UCUM conversion (mass, length, …) is not implemented.
fn quantity_compare(
  av: Float,
  au: String,
  bv: Float,
  bu: String,
) -> Option(Order) {
  case unit_seconds(au), unit_seconds(bu) {
    // Calendar durations (day/week/…) compare via seconds.
    Ok(sa), Ok(sb) -> Some(float.compare(av *. sa, bv *. sb))
    _, _ ->
      case normalize_unit(au) == normalize_unit(bu) {
        True -> Some(float.compare(av, bv))
        // Otherwise defer to the UCUM engine for real unit conversion.
        False -> ucum_compare(av, au, bv, bu)
      }
  }
}

/// Compare two quantities by converting the first into the second's unit with
/// the UCUM engine. Incommensurable/unknown units -> indeterminate (empty).
fn ucum_compare(av: Float, au: String, bv: Float, bu: String) -> Option(Order) {
  let u = ucum.new()
  case ucum.convert(u, av, au, bu) {
    Ok(a_in_b) -> Some(float.compare(a_in_b, bv))
    Error(_) -> None
  }
}

fn unit_seconds(unit: String) -> Result(Float, Nil) {
  case normalize_unit(unit) {
    "second" -> Ok(1.0)
    "minute" -> Ok(60.0)
    "hour" -> Ok(3600.0)
    "day" -> Ok(86_400.0)
    "week" -> Ok(604_800.0)
    _ -> Error(Nil)
  }
}

fn normalize_unit(unit: String) -> String {
  case unit {
    "second" | "seconds" | "s" -> "second"
    "minute" | "minutes" | "min" -> "minute"
    "hour" | "hours" | "h" -> "hour"
    "day" | "days" | "d" -> "day"
    "week" | "weeks" | "wk" -> "week"
    "month" | "months" | "mo" -> "month"
    "year" | "years" | "a" -> "year"
    other -> other
  }
}

// --- equality ---

fn equality(
  left: Collection,
  right: Collection,
  want_equal: Bool,
) -> Result(Collection, EvaluationError) {
  case left, right {
    [], _ -> Ok([])
    _, [] -> Ok([])
    // Quantities compare by unit (time units convert; incomparable -> empty).
    [value.Quantity(av, au)], [value.Quantity(bv, bu)] ->
      case quantity_compare(av, au, bv, bu) {
        Some(Eq) -> Ok([value.Boolean(want_equal)])
        Some(_) -> Ok([value.Boolean(!want_equal)])
        None -> Ok([])
      }
    // Two temporal singletons use precision semantics: an indeterminate
    // comparison (different precision, overlapping) yields empty.
    [lv], [rv] ->
      case datetime.compare(lv, rv) {
        Ok(Some(Eq)) -> Ok([value.Boolean(want_equal)])
        Ok(Some(_)) -> Ok([value.Boolean(!want_equal)])
        Ok(None) -> Ok([])
        Error(_) -> Ok([bool_result(values_equal(lv, rv), want_equal)])
      }
    _, _ -> Ok([bool_result(collections_equal(left, right), want_equal)])
  }
}

fn bool_result(equal: Bool, want_equal: Bool) -> FhirValue {
  value.Boolean(case want_equal {
    True -> equal
    False -> !equal
  })
}

fn collections_equal(a: Collection, b: Collection) -> Bool {
  case list.length(a) == list.length(b) {
    False -> False
    True ->
      list.zip(a, b)
      |> list.all(fn(pair) { values_equal(pair.0, pair.1) })
  }
}

/// FHIRPath `~`: collections are equivalent when they have the same items in
/// any order (empty ~ empty is true). Item equivalence is looser than equality:
/// strings compare case- and whitespace-insensitively; Integer/Decimal by value.
fn equivalent(left: Collection, right: Collection) -> Bool {
  case list.length(left) == list.length(right) {
    False -> False
    True -> multiset_equivalent(left, right)
  }
}

fn multiset_equivalent(left: Collection, right: Collection) -> Bool {
  case left {
    [] -> True
    [x, ..rest] ->
      case remove_first_equivalent(x, right, []) {
        Ok(remaining) -> multiset_equivalent(rest, remaining)
        Error(_) -> False
      }
  }
}

fn remove_first_equivalent(
  x: FhirValue,
  items: Collection,
  seen: Collection,
) -> Result(Collection, Nil) {
  case items {
    [] -> Error(Nil)
    [y, ..rest] ->
      case value_equivalent(x, y) {
        True -> Ok(list.append(list.reverse(seen), rest))
        False -> remove_first_equivalent(x, rest, [y, ..seen])
      }
  }
}

fn value_equivalent(a: FhirValue, b: FhirValue) -> Bool {
  case a, b {
    value.String(x), value.String(y) -> norm_string(x) == norm_string(y)
    _, _ ->
      case to_num(a), to_num(b) {
        Ok(na), Ok(nb) -> to_float(na) == to_float(nb)
        _, _ -> values_equal(a, b)
      }
  }
}

/// Lowercase and collapse internal whitespace for string equivalence.
fn norm_string(s: String) -> String {
  s
  |> string.lowercase
  |> string.split(" ")
  |> list.filter(fn(w) { w != "" })
  |> list.map(string.trim)
  |> collapse_join
}

fn collapse_join(words: List(String)) -> String {
  case words {
    [] -> ""
    _ -> join_words(words, "")
  }
}

fn join_words(words: List(String), acc: String) -> String {
  case words {
    [] -> acc
    [w, ..rest] ->
      case acc {
        "" -> join_words(rest, w)
        _ -> join_words(rest, acc <> " " <> w)
      }
  }
}

fn values_equal(a: FhirValue, b: FhirValue) -> Bool {
  case to_num(a), to_num(b) {
    Ok(na), Ok(nb) -> to_float(na) == to_float(nb)
    _, _ ->
      case a, b {
        value.Boolean(x), value.Boolean(y) -> x == y
        value.String(x), value.String(y) -> x == y
        value.Date(x), value.Date(y)
        | value.DateTime(x), value.DateTime(y)
        | value.Time(x), value.Time(y)
        -> x == y
        _, _ -> a == b
      }
  }
}

/// `&` renders a singleton as a string, treating empty as "".
fn as_concat_string(c: Collection) -> String {
  case c {
    [] -> ""
    [value.String(s)] -> s
    [value.Integer(i)] -> int.to_string(i)
    [value.Decimal(f)] -> float.to_string(f)
    [value.Boolean(True)] -> "true"
    [value.Boolean(False)] -> "false"
    [value.Date(s)] | [value.DateTime(s)] | [value.Time(s)] -> s
    _ -> ""
  }
}

// --- union ---

/// FHIRPath `|`: merge two collections and eliminate duplicates, preserving the
/// order of first appearance (left collection first).
fn union(left: Collection, right: Collection) -> Collection {
  list.append(left, right)
  |> dedup([])
}

fn dedup(items: Collection, seen: Collection) -> Collection {
  case items {
    [] -> []
    [x, ..rest] ->
      case list.any(seen, fn(y) { values_equal(x, y) }) {
        True -> dedup(rest, seen)
        False -> [x, ..dedup(rest, [x, ..seen])]
      }
  }
}

// --- membership ---

fn membership(
  needle: Collection,
  haystack: Collection,
) -> Result(Collection, EvaluationError) {
  case needle {
    [] -> Ok([])
    [x] -> Ok([value.Boolean(list.any(haystack, fn(y) { values_equal(x, y) }))])
    _ ->
      Error(error.type_error(
        "Left operand of 'in' must be a single value",
        "binary operation",
      ))
  }
}

// --- three-valued logic ---

fn logical(
  left: Collection,
  right: Collection,
  op: String,
) -> Result(Collection, EvaluationError) {
  case as_bool(left), as_bool(right) {
    Ok(l), Ok(r) -> Ok(logic_result(op, l, r))
    Error(e), _ -> Error(e)
    _, Error(e) -> Error(e)
  }
}

fn as_bool(c: Collection) -> Result(Option(Bool), EvaluationError) {
  case c {
    [] -> Ok(None)
    [value.Boolean(b)] -> Ok(Some(b))
    [_] ->
      Error(error.type_error(
        "Logical operator requires a Boolean operand",
        "binary operation",
      ))
    _ ->
      Error(error.type_error(
        "Logical operator requires a single Boolean",
        "binary operation",
      ))
  }
}

fn logic_result(op: String, l: Option(Bool), r: Option(Bool)) -> Collection {
  case op {
    "and" ->
      case l, r {
        Some(False), _ -> [value.Boolean(False)]
        _, Some(False) -> [value.Boolean(False)]
        Some(True), Some(True) -> [value.Boolean(True)]
        _, _ -> []
      }
    "or" ->
      case l, r {
        Some(True), _ -> [value.Boolean(True)]
        _, Some(True) -> [value.Boolean(True)]
        Some(False), Some(False) -> [value.Boolean(False)]
        _, _ -> []
      }
    "xor" ->
      case l, r {
        Some(x), Some(y) -> [value.Boolean(x != y)]
        _, _ -> []
      }
    "implies" ->
      case l, r {
        Some(True), Some(y) -> [value.Boolean(y)]
        Some(True), None -> []
        Some(False), _ -> [value.Boolean(True)]
        None, Some(True) -> [value.Boolean(True)]
        None, _ -> []
      }
    _ -> []
  }
}
