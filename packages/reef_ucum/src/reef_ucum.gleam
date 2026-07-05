//// reef_ucum — a UCUM (Unified Code for Units of Measure) engine in Gleam.
////
//// Parse a unit expression, reduce it to canonical form (a scale factor over
//// the 7 base dimensions), test commensurability, and convert values between
//// commensurable units. Our own implementation; ideas from octofhir/ucum-rs.

import reef_ucum/engine
import reef_ucum/types.{type EvalResult, type UcumError, DimensionMismatch}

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

/// Whether two units are commensurable (share the same dimension).
pub fn comparable(ucum: Ucum, a: String, b: String) -> Result(Bool, UcumError) {
  case engine.analyse(ucum.registry, a), engine.analyse(ucum.registry, b) {
    Ok(ra), Ok(rb) -> Ok(ra.dim == rb.dim)
    Error(e), _ -> Error(e)
    _, Error(e) -> Error(e)
  }
}

/// Convert `value` from unit `from` to unit `to`. Fails if the units are not
/// commensurable. Linear (ratio) conversion; offset units are approximated.
pub fn convert(
  ucum: Ucum,
  value: Float,
  from: String,
  to: String,
) -> Result(Float, UcumError) {
  case engine.analyse(ucum.registry, from), engine.analyse(ucum.registry, to) {
    Ok(a), Ok(b) ->
      case a.dim == b.dim {
        True -> Ok({ value *. a.factor +. a.offset -. b.offset } /. b.factor)
        False -> Error(DimensionMismatch(from, to))
      }
    Error(e), _ -> Error(e)
    _, Error(e) -> Error(e)
  }
}
