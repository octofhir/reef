//// Special (non-ratio) UCUM units: temperature offsets, logarithmic units
//// (Bel/Neper/dB), pH, prism dioptre, homeopathic potencies. Each is defined by
//// a named conversion function in ucum-essence.xml.
////
//// `to_base` maps a value in the special unit to its (linear) reference unit;
//// `from_base` is the inverse. e.g. Celsius `to_base(c) = c + 273.15` (Kelvin).

@external(erlang, "ucum_ffi", "ln")
fn ln(x: Float) -> Float

@external(erlang, "ucum_ffi", "log10")
fn log10(x: Float) -> Float

@external(erlang, "ucum_ffi", "log2")
fn log2(x: Float) -> Float

@external(erlang, "ucum_ffi", "exp")
fn exp(x: Float) -> Float

@external(erlang, "ucum_ffi", "tan")
fn tan(x: Float) -> Float

@external(erlang, "ucum_ffi", "atan")
fn atan(x: Float) -> Float

@external(erlang, "ucum_ffi", "pow")
fn pow(base: Float, e: Float) -> Float

/// True if `fn_name` names a special conversion this module implements.
pub fn is_known(fn_name: String) -> Bool {
  case to_base(fn_name, 1.0) {
    Ok(_) -> True
    Error(_) -> False
  }
}

/// The reference unit our `to_base`/`from_base` formulas map to — the canonical
/// output of the function, not the (function-scaled) `ref` in ucum-essence.xml.
pub fn ref_unit(fn_name: String) -> String {
  case fn_name {
    "Cel" | "degF" | "degRe" -> "K"
    "pH" -> "mol/l"
    "tanTimes100" | "100tan" -> "rad"
    _ -> "1"
  }
}

/// Special value -> reference-unit value.
pub fn to_base(fn_name: String, x: Float) -> Result(Float, Nil) {
  case fn_name {
    "Cel" -> Ok(x +. 273.15)
    "degF" -> Ok({ x +. 459.67 } *. 5.0 /. 9.0)
    "degRe" -> Ok(x *. 5.0 /. 4.0 +. 273.15)
    // pH: value -> mol/l = 10^(-pH)
    "pH" -> Ok(pow(10.0, 0.0 -. x))
    // Bel / Neper — the value is a logarithmic level; base is the ratio.
    "lg" -> Ok(pow(10.0, x))
    "ln" -> Ok(exp(x))
    "ld" -> Ok(pow(2.0, x))
    // Field bels (B[V], B[mV], …): level = 2*lg(ratio) -> ratio = 10^(x/2)
    "lgTimes2" -> Ok(pow(10.0, x /. 2.0))
    // Prism dioptre: value -> radians = tan(x/100)
    "tanTimes100" | "100tan" -> Ok(tan(x /. 100.0))
    "sqrt" -> Ok(x *. x)
    "hpX" -> Ok(pow(10.0, 0.0 -. x))
    "hpC" -> Ok(pow(100.0, 0.0 -. x))
    "hpM" -> Ok(pow(1000.0, 0.0 -. x))
    "hpQ" -> Ok(pow(50_000.0, 0.0 -. x))
    _ -> Error(Nil)
  }
}

/// Reference-unit value -> special value.
pub fn from_base(fn_name: String, x: Float) -> Result(Float, Nil) {
  case fn_name {
    "Cel" -> Ok(x -. 273.15)
    "degF" -> Ok(x *. 9.0 /. 5.0 -. 459.67)
    "degRe" -> Ok({ x -. 273.15 } *. 4.0 /. 5.0)
    "pH" -> Ok(0.0 -. log10(x))
    "lg" -> Ok(log10(x))
    "ln" -> Ok(ln(x))
    "ld" -> Ok(log2(x))
    "lgTimes2" -> Ok(2.0 *. log10(x))
    "tanTimes100" | "100tan" -> Ok(100.0 *. atan(x))
    "sqrt" -> Ok(pow(x, 0.5))
    "hpX" -> Ok(0.0 -. log10(x))
    "hpC" -> Ok(0.0 -. log10(x) /. 2.0)
    "hpM" -> Ok(0.0 -. log10(x) /. 3.0)
    "hpQ" -> Ok(0.0 -. ln(x) /. ln(50_000.0))
    _ -> Error(Nil)
  }
}
