//// The UCUM registry index and canonical evaluator.
////
//// A `Registry` indexes the generated tables for lookup. `evaluate` reduces a
//// parsed unit expression to its canonical form (factor + 7-dimension vector +
//// offset), resolving each symbol by exact match, then metric-prefix split,
//// expanding derived units recursively down to base dimensions.

import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/list
import gleam/string
import reef_ucum/parser
import reef_ucum/registry
import reef_ucum/special
import reef_ucum/types.{
  type Dimension, type EvalResult, type Expr, type UcumError, EvalResult,
  Numeric, Power, Product, Quotient, Symbol, UnitNotFound,
}

pub type Registry {
  Registry(
    units: Dict(String, registry.UnitDef),
    bases: Dict(String, String),
    prefixes: List(#(String, Float)),
    /// Precomputed canonical form per unit code, so `analyse` of a defined unit
    /// is an O(1) lookup instead of a recursive expansion.
    canon: Dict(String, EvalResult),
  )
}

@external(erlang, "ucum_ffi", "cache_get")
fn cache_get() -> Result(Registry, Nil)

@external(erlang, "ucum_ffi", "cache_put")
fn cache_put(reg: Registry) -> Nil

/// Build (and cache) the registry index. First call builds the dictionaries;
/// subsequent calls return the cached registry in O(1).
pub fn load() -> Registry {
  case cache_get() {
    Ok(reg) -> reg
    Error(_) -> {
      let reg = build()
      cache_put(reg)
      reg
    }
  }
}

fn build() -> Registry {
  let units =
    registry.units()
    |> list.map(fn(u) { #(u.code, u) })
    |> dict.from_list
  let bases =
    registry.base_units()
    |> list.map(fn(b) { #(b.code, b.dim) })
    |> dict.from_list
  // Longest prefix codes first so `da`, `Ki` etc. win over single letters.
  let prefixes =
    registry.prefixes()
    |> list.map(fn(p) { #(p.code, p.magnitude) })
    |> list.sort(fn(a, b) {
      int.compare(string.length(b.0), string.length(a.0))
    })

  // Resolve every defined unit once (recursively, using the un-memoized
  // registry) and cache the result so runtime lookups are O(1).
  let base = Registry(units, bases, prefixes, dict.new())
  let canon =
    list.fold(registry.units(), dict.new(), fn(acc, u) {
      case resolve_symbol(base, u.code) {
        Ok(r) -> dict.insert(acc, u.code, r)
        Error(_) -> acc
      }
    })
  Registry(units, bases, prefixes, canon)
}

/// Canonicalize a unit expression string.
pub fn analyse(reg: Registry, unit: String) -> Result(EvalResult, UcumError) {
  case parser.parse(unit) {
    Ok(expr) -> evaluate(reg, expr)
    Error(e) -> Error(e)
  }
}

/// How a unit maps values to/from the canonical base: a plain scale, or a
/// special (non-ratio) function over a reference unit.
pub type Conv {
  Linear(factor: Float)
  Special(fn_name: String, ref_factor: Float)
}

/// Resolve a unit for conversion — its dimension plus its value mapping. A bare
/// special unit uses its named function; everything else is a linear scale.
pub fn convertible(
  reg: Registry,
  unit: String,
) -> Result(#(Dimension, Conv), UcumError) {
  case dict.get(reg.units, unit) {
    Ok(u) ->
      case u.is_special {
        True ->
          case analyse(reg, special.ref_unit(u.special_fn)) {
            Ok(r) -> Ok(#(r.dim, Special(u.special_fn, r.factor)))
            Error(e) -> Error(e)
          }
        False -> linear_convertible(reg, unit)
      }
    Error(_) -> linear_convertible(reg, unit)
  }
}

fn linear_convertible(
  reg: Registry,
  unit: String,
) -> Result(#(Dimension, Conv), UcumError) {
  case analyse(reg, unit) {
    Ok(r) -> Ok(#(r.dim, Linear(r.factor)))
    Error(e) -> Error(e)
  }
}

/// Reduce an expression to its canonical form.
pub fn evaluate(reg: Registry, expr: Expr) -> Result(EvalResult, UcumError) {
  case expr {
    Numeric(v) -> Ok(EvalResult(v, types.zero(), 0.0))
    Symbol(code) -> resolve_symbol(reg, code)
    Power(base, exp) ->
      case evaluate(reg, base) {
        Ok(r) ->
          Ok(EvalResult(pow(r.factor, exp), types.scale(r.dim, exp), 0.0))
        Error(e) -> Error(e)
      }
    Product(factors) ->
      eval_product(reg, factors, EvalResult(1.0, types.zero(), 0.0))
    Quotient(num, den) ->
      case evaluate(reg, num), evaluate(reg, den) {
        Ok(n), Ok(d) ->
          Ok(EvalResult(n.factor /. d.factor, types.subtract(n.dim, d.dim), 0.0))
        Error(e), _ -> Error(e)
        _, Error(e) -> Error(e)
      }
  }
}

fn eval_product(
  reg: Registry,
  factors: List(types.Factor),
  acc: EvalResult,
) -> Result(EvalResult, UcumError) {
  case factors {
    [] -> Ok(acc)
    [types.Factor(fexpr, exp), ..rest] ->
      case evaluate(reg, fexpr) {
        Ok(r) ->
          eval_product(
            reg,
            rest,
            EvalResult(
              acc.factor *. pow(r.factor, exp),
              types.add(acc.dim, types.scale(r.dim, exp)),
              0.0,
            ),
          )
        Error(e) -> Error(e)
      }
  }
}

/// Resolve a single symbol: unity, base unit, exact derived unit, or a metric
/// prefix applied to a metric unit.
fn resolve_symbol(
  reg: Registry,
  code: String,
) -> Result(EvalResult, UcumError) {
  case code {
    "1" | "" -> Ok(EvalResult(1.0, types.zero(), 0.0))
    _ ->
      case dict.get(reg.bases, code) {
        Ok(dim_letter) ->
          Ok(EvalResult(1.0, types.from_letter(dim_letter), 0.0))
        Error(_) ->
          // Memoized canonical form, when available.
          case dict.get(reg.canon, code) {
            Ok(r) -> Ok(r)
            Error(_) ->
              case dict.get(reg.units, code) {
                Ok(unit) -> resolve_unit(reg, unit)
                Error(_) -> resolve_prefixed(reg, code)
              }
          }
      }
  }
}

/// A derived unit: `factor` * canonical(ref_unit).
fn resolve_unit(
  reg: Registry,
  unit: registry.UnitDef,
) -> Result(EvalResult, UcumError) {
  case unit.ref_unit {
    "" | "1" -> Ok(EvalResult(unit.factor, types.zero(), 0.0))
    ref ->
      case analyse(reg, ref) {
        Ok(r) -> Ok(EvalResult(unit.factor *. r.factor, r.dim, 0.0))
        Error(e) -> Error(e)
      }
  }
}

/// Try each metric prefix (longest first); the remainder must be a metric unit.
fn resolve_prefixed(
  reg: Registry,
  code: String,
) -> Result(EvalResult, UcumError) {
  try_prefixes(reg, code, reg.prefixes)
}

fn try_prefixes(
  reg: Registry,
  code: String,
  prefixes: List(#(String, Float)),
) -> Result(EvalResult, UcumError) {
  case prefixes {
    [] -> Error(UnitNotFound(code))
    [#(pcode, mag), ..rest] ->
      case string.starts_with(code, pcode) {
        True -> {
          let remainder = string.drop_start(code, string.length(pcode))
          case metric_unit(reg, remainder) {
            Ok(unit) ->
              case resolve_unit(reg, unit) {
                Ok(r) -> Ok(EvalResult(mag *. r.factor, r.dim, 0.0))
                Error(_) -> try_prefixes(reg, code, rest)
              }
            Error(_) ->
              case metric_base(reg, remainder) {
                Ok(dim_letter) ->
                  Ok(EvalResult(mag, types.from_letter(dim_letter), 0.0))
                Error(_) -> try_prefixes(reg, code, rest)
              }
          }
        }
        False -> try_prefixes(reg, code, rest)
      }
  }
}

fn metric_unit(reg: Registry, code: String) -> Result(registry.UnitDef, Nil) {
  case dict.get(reg.units, code) {
    Ok(u) ->
      case u.is_metric {
        True -> Ok(u)
        False -> Error(Nil)
      }
    Error(_) -> Error(Nil)
  }
}

fn metric_base(reg: Registry, code: String) -> Result(String, Nil) {
  // All base units are metric.
  dict.get(reg.bases, code)
}

fn pow(base: Float, exp: Int) -> Float {
  case float.power(base, int.to_float(exp)) {
    Ok(v) -> v
    Error(_) -> 1.0
  }
}
