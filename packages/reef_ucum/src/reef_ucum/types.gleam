//// Core UCUM data model: the 7-dimension vector, the unit-expression AST, and
//// the canonical evaluation result (a scale factor + dimension + offset).

/// A UCUM dimension as exponents over the 7 base dimensions, in the fixed order
/// L (length), M (mass), T (time), A (plane angle), C (temperature),
/// Q (electric charge), F (luminous intensity).
pub type Dimension {
  Dimension(l: Int, m: Int, t: Int, a: Int, c: Int, q: Int, f: Int)
}

pub fn zero() -> Dimension {
  Dimension(0, 0, 0, 0, 0, 0, 0)
}

/// The base dimension for a UCUM base-unit `dim` letter.
pub fn from_letter(letter: String) -> Dimension {
  case letter {
    "L" -> Dimension(1, 0, 0, 0, 0, 0, 0)
    "M" -> Dimension(0, 1, 0, 0, 0, 0, 0)
    "T" -> Dimension(0, 0, 1, 0, 0, 0, 0)
    "A" -> Dimension(0, 0, 0, 1, 0, 0, 0)
    "C" -> Dimension(0, 0, 0, 0, 1, 0, 0)
    "Q" -> Dimension(0, 0, 0, 0, 0, 1, 0)
    "F" -> Dimension(0, 0, 0, 0, 0, 0, 1)
    _ -> zero()
  }
}

pub fn add(x: Dimension, y: Dimension) -> Dimension {
  Dimension(
    x.l + y.l,
    x.m + y.m,
    x.t + y.t,
    x.a + y.a,
    x.c + y.c,
    x.q + y.q,
    x.f + y.f,
  )
}

pub fn subtract(x: Dimension, y: Dimension) -> Dimension {
  Dimension(
    x.l - y.l,
    x.m - y.m,
    x.t - y.t,
    x.a - y.a,
    x.c - y.c,
    x.q - y.q,
    x.f - y.f,
  )
}

pub fn scale(x: Dimension, n: Int) -> Dimension {
  Dimension(x.l * n, x.m * n, x.t * n, x.a * n, x.c * n, x.q * n, x.f * n)
}

pub fn is_dimensionless(x: Dimension) -> Bool {
  x == zero()
}

/// The canonical form of a unit expression: `factor` times the base dimensions
/// in `dim`, with an additive `offset` (used by linear-offset units like °C).
pub type EvalResult {
  EvalResult(factor: Float, dim: Dimension, offset: Float)
}

/// A parsed UCUM unit expression.
pub type Expr {
  Product(List(Factor))
  Quotient(Expr, Expr)
  Power(Expr, Int)
  Numeric(Float)
  Symbol(String)
}

pub type Factor {
  Factor(expr: Expr, exponent: Int)
}

pub type UcumError {
  ParseError(message: String)
  UnitNotFound(code: String)
  DimensionMismatch(from: String, to: String)
  OffsetInComplex(message: String)
}
