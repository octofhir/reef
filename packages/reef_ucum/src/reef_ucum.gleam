//// reef_ucum — a UCUM (Unified Code for Units of Measure) engine in Gleam.
////
//// Parse a unit expression, reduce it to canonical form (a scale factor over
//// the 7 base dimensions), test commensurability, convert values between
//// commensurable units (including non-ratio units like °C, dB and pH), and do
//// unit arithmetic. Our own implementation; ideas from octofhir/ucum-rs.

import gleam/float
import gleam/list
import gleam/string
import reef_ucum/engine.{Linear, Special}
import reef_ucum/registry
import reef_ucum/special
import reef_ucum/types.{
  type Dimension, type EvalResult, type UcumError, DimensionMismatch,
}

/// A unit registry entry surfaced by search.
pub type UnitInfo {
  UnitInfo(code: String, name: String, property: String)
}

/// An opaque handle to the loaded unit registry. Build once, reuse across calls.
pub type Ucum {
  Ucum(registry: engine.Registry)
}

/// Load the UCUM registry. Reuse the returned handle for many operations.
pub fn new() -> Ucum {
  Ucum(engine.load())
}

/// Validate that a unit expression parses and resolves.
pub fn validate(ucum: Ucum, unit: String) -> Bool {
  case engine.analyse(ucum.registry, unit) {
    Ok(_) -> True
    Error(_) -> False
  }
}

/// Canonicalize a unit expression to its `factor`, `dim` and `offset`.
pub fn canonical(ucum: Ucum, unit: String) -> Result(EvalResult, UcumError) {
  engine.analyse(ucum.registry, unit)
}

/// The canonical dimension of a unit expression.
pub fn dimension(ucum: Ucum, unit: String) -> Result(Dimension, UcumError) {
  case engine.analyse(ucum.registry, unit) {
    Ok(r) -> Ok(r.dim)
    Error(e) -> Error(e)
  }
}

/// Whether a unit expression is dimensionless.
pub fn is_dimensionless(ucum: Ucum, unit: String) -> Result(Bool, UcumError) {
  case engine.analyse(ucum.registry, unit) {
    Ok(r) -> Ok(types.is_dimensionless(r.dim))
    Error(e) -> Error(e)
  }
}

/// Whether two units are commensurable (share the same dimension).
pub fn comparable(ucum: Ucum, a: String, b: String) -> Result(Bool, UcumError) {
  case engine.analyse(ucum.registry, a), engine.analyse(ucum.registry, b) {
    Ok(ra), Ok(rb) -> Ok(ra.dim == rb.dim)
    Error(e), _ -> Error(e)
    _, Error(e) -> Error(e)
  }
}

/// Convert `value` from unit `from` to unit `to`. Fails if the units are not
/// commensurable. Handles non-ratio units (temperature, log, pH) via their
/// special conversion functions.
pub fn convert(
  ucum: Ucum,
  value: Float,
  from: String,
  to: String,
) -> Result(Float, UcumError) {
  case
    engine.convertible(ucum.registry, from),
    engine.convertible(ucum.registry, to)
  {
    Ok(#(dim_f, conv_f)), Ok(#(dim_t, conv_t)) ->
      case dim_f == dim_t {
        True -> {
          let base = to_base(conv_f, value)
          Ok(from_base(conv_t, base))
        }
        False -> Error(DimensionMismatch(from, to))
      }
    Error(e), _ -> Error(e)
    _, Error(e) -> Error(e)
  }
}

fn to_base(conv: engine.Conv, value: Float) -> Float {
  case conv {
    Linear(factor) -> value *. factor
    Special(fn_name, ref_factor) ->
      case special.to_base(fn_name, value) {
        Ok(v) -> v *. ref_factor
        Error(_) -> value *. ref_factor
      }
  }
}

fn from_base(conv: engine.Conv, base: Float) -> Float {
  case conv {
    Linear(factor) -> base /. factor
    Special(fn_name, ref_factor) ->
      case special.from_base(fn_name, base /. ref_factor) {
        Ok(v) -> v
        Error(_) -> base /. ref_factor
      }
  }
}

/// A human-readable name for a unit: the registry name for a known code,
/// otherwise the canonical form.
pub fn display_name(ucum: Ucum, unit: String) -> String {
  case info(unit) {
    Ok(i) if i.name != "" -> i.name
    _ ->
      case canonical_string(ucum, unit) {
        Ok(s) -> s
        Error(_) -> unit
      }
  }
}

/// Look up a unit's metadata by exact code.
pub fn info(unit: String) -> Result(UnitInfo, Nil) {
  registry.units()
  |> list.find(fn(u) { u.code == unit })
  |> result_map(fn(u) { UnitInfo(u.code, u.name, u.property) })
}

/// Search units whose code or name contains `query` (case-insensitive).
pub fn search(query: String) -> List(UnitInfo) {
  let q = string.lowercase(query)
  registry.units()
  |> list.filter(fn(u) {
    string.contains(string.lowercase(u.code), q)
    || string.contains(string.lowercase(u.name), q)
  })
  |> list.map(fn(u) { UnitInfo(u.code, u.name, u.property) })
}

/// Units belonging to a given physical property (e.g. "mass", "length").
pub fn search_by_property(property: String) -> List(UnitInfo) {
  registry.units()
  |> list.filter(fn(u) { u.property == property })
  |> list.map(fn(u) { UnitInfo(u.code, u.name, u.property) })
}

/// The distinct set of properties in the registry.
pub fn properties() -> List(String) {
  registry.units()
  |> list.map(fn(u) { u.property })
  |> list.filter(fn(p) { p != "" })
  |> unique
}

fn unique(items: List(String)) -> List(String) {
  list.fold(items, [], fn(acc, x) {
    case list.contains(acc, x) {
      True -> acc
      False -> [x, ..acc]
    }
  })
  |> list.reverse
}

fn result_map(r: Result(a, e), f: fn(a) -> b) -> Result(b, e) {
  case r {
    Ok(v) -> Ok(f(v))
    Error(e) -> Error(e)
  }
}

/// The scale factor of `unit` relative to its canonical base units.
pub fn factor(ucum: Ucum, unit: String) -> Result(Float, UcumError) {
  case engine.analyse(ucum.registry, unit) {
    Ok(r) -> Ok(r.factor)
    Error(e) -> Error(e)
  }
}

/// Multiply two units: returns the canonical form of `a.b`.
pub fn multiply(
  ucum: Ucum,
  a: String,
  b: String,
) -> Result(EvalResult, UcumError) {
  engine.analyse(ucum.registry, "(" <> a <> ").(" <> b <> ")")
}

/// Divide two units: returns the canonical form of `a/b`.
pub fn divide(
  ucum: Ucum,
  a: String,
  b: String,
) -> Result(EvalResult, UcumError) {
  engine.analyse(ucum.registry, "(" <> a <> ")/(" <> b <> ")")
}

/// Canonical string form: `factor` followed by base-dimension symbols, e.g.
/// `mm` -> "0.001 m", `N` -> "1000.0 g.m.s-2".
pub fn canonical_string(ucum: Ucum, unit: String) -> Result(String, UcumError) {
  case engine.analyse(ucum.registry, unit) {
    Ok(r) -> Ok(float.to_string(r.factor) <> " " <> dim_string(r.dim))
    Error(e) -> Error(e)
  }
}

fn dim_string(d: Dimension) -> String {
  [
    #("m", d.l),
    #("g", d.m),
    #("s", d.t),
    #("rad", d.a),
    #("K", d.c),
    #("C", d.q),
    #("cd", d.f),
  ]
  |> list_filter_map(fn(pair) {
    case pair.1 {
      0 -> Error(Nil)
      1 -> Ok(pair.0)
      n -> Ok(pair.0 <> int_to_string(n))
    }
  })
  |> join(".")
}

// Small local helpers to keep the public module import-light.

fn list_filter_map(items: List(a), f: fn(a) -> Result(b, Nil)) -> List(b) {
  case items {
    [] -> []
    [x, ..rest] ->
      case f(x) {
        Ok(v) -> [v, ..list_filter_map(rest, f)]
        Error(_) -> list_filter_map(rest, f)
      }
  }
}

fn join(items: List(String), sep: String) -> String {
  case items {
    [] -> "1"
    [x] -> x
    [x, ..rest] -> x <> sep <> join(rest, sep)
  }
}

@external(erlang, "erlang", "integer_to_binary")
fn int_to_string(n: Int) -> String
