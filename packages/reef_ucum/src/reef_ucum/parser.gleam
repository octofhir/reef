//// UCUM unit-expression parser: tokenizer + recursive-descent parser producing
//// the `Expr` AST. Grammar (UCUM §7):
////
////   expression := ['/'] product ( '/' product )*     -- '/' left-associative
////   product    := factor ( ['.'] factor )*           -- '.' or adjacency
////   factor     := base [ '^' int | int ] {annot}*
////   base       := symbol | int | '10*'int | '10^'int | '(' expression ')'
////
//// Numbers in expressions are integers; `.` is always multiplication.

import gleam/float
import gleam/int
import gleam/list
import gleam/string
import reef_ucum/types.{
  type Expr, type Factor, type UcumError, Factor, Numeric, ParseError, Power,
  Product, Quotient, Symbol,
}

type Token {
  TSymbol(String)
  TNumber(Float)
  TDot
  TSlash
  TCaret
  TLParen
  TRParen
}

/// Parse a UCUM unit expression string into an `Expr`.
pub fn parse(input: String) -> Result(Expr, UcumError) {
  case input {
    "" -> Error(ParseError("empty unit expression"))
    _ -> {
      // Normalize the micro sign to `u`.
      let normalized = string.replace(input, "µ", "u")
      case tokenize(normalized, 0, []) {
        Error(e) -> Error(e)
        Ok(tokens) -> {
          let tokens = list.reverse(tokens)
          case parse_expression(tokens) {
            Ok(#(expr, [])) -> Ok(expr)
            Ok(#(_, _leftover)) ->
              Error(ParseError("unexpected trailing input in " <> input))
            Error(e) -> Error(e)
          }
        }
      }
    }
  }
}

// --- tokenizer ---

fn tokenize(
  s: String,
  pos: Int,
  acc: List(Token),
) -> Result(List(Token), UcumError) {
  case at(s, pos) {
    "" -> Ok(acc)
    " " -> tokenize(s, pos + 1, acc)
    "." -> tokenize(s, pos + 1, [TDot, ..acc])
    "/" -> tokenize(s, pos + 1, [TSlash, ..acc])
    "^" -> tokenize(s, pos + 1, [TCaret, ..acc])
    "(" -> tokenize(s, pos + 1, [TLParen, ..acc])
    ")" -> tokenize(s, pos + 1, [TRParen, ..acc])
    "{" -> {
      // Annotation — skip to the closing brace.
      let end = index_of(s, "}", pos + 1)
      tokenize(s, end + 1, acc)
    }
    "1" ->
      case slice(s, pos, 3) {
        "10*" -> tokenize_tenpower(s, pos + 3, acc)
        _ ->
          case slice(s, pos, 3) == "10^" {
            True -> tokenize_tenpower(s, pos + 3, acc)
            False -> tokenize_number(s, pos, acc)
          }
      }
    c ->
      case is_digit(c) {
        True -> tokenize_number(s, pos, acc)
        False -> tokenize_symbol(s, pos, acc)
      }
  }
}

fn tokenize_tenpower(
  s: String,
  pos: Int,
  acc: List(Token),
) -> Result(List(Token), UcumError) {
  let #(exp, end) = read_signed_int(s, pos)
  tokenize(s, end, [TNumber(pow10(exp)), ..acc])
}

fn tokenize_number(
  s: String,
  pos: Int,
  acc: List(Token),
) -> Result(List(Token), UcumError) {
  let #(n, end) = read_digits(s, pos, "")
  case int.parse(n) {
    Ok(v) -> tokenize(s, end, [TNumber(int.to_float(v)), ..acc])
    Error(_) -> Error(ParseError("invalid number: " <> n))
  }
}

/// Read a unit symbol (a `[bracket]` block is atomic), then an optional implicit
/// exponent (a signed integer immediately following, e.g. `m-1`, `s2`).
fn tokenize_symbol(
  s: String,
  pos: Int,
  acc: List(Token),
) -> Result(List(Token), UcumError) {
  let #(sym, end) = read_symbol(s, pos, "")
  case sym {
    "" -> Error(ParseError("unexpected character at " <> int.to_string(pos)))
    _ ->
      case read_optional_exponent(s, end) {
        Ok(#(exp, end2)) ->
          tokenize(s, end2, [TNumber(int.to_float(exp)), TSymbol(sym), ..acc])
        Error(_) -> tokenize(s, end, [TSymbol(sym), ..acc])
      }
  }
}

fn read_symbol(s: String, pos: Int, acc: String) -> #(String, Int) {
  case at(s, pos) {
    "[" -> {
      let close = index_of(s, "]", pos + 1)
      let block = slice(s, pos, close - pos + 1)
      read_symbol(s, close + 1, acc <> block)
    }
    c ->
      case is_symbol_char(c) {
        True -> read_symbol(s, pos + 1, acc <> c)
        False -> #(acc, pos)
      }
  }
}

/// A signed integer directly after a symbol is its exponent; anything else means
/// there is no implicit exponent.
fn read_optional_exponent(s: String, pos: Int) -> Result(#(Int, Int), Nil) {
  case at(s, pos) {
    "+" -> parse_int_at(s, pos + 1, 1)
    "-" -> parse_int_at(s, pos + 1, -1)
    c ->
      case is_digit(c) {
        True -> parse_int_at(s, pos, 1)
        False -> Error(Nil)
      }
  }
}

fn parse_int_at(s: String, pos: Int, sign: Int) -> Result(#(Int, Int), Nil) {
  let #(digits, end) = read_digits(s, pos, "")
  case int.parse(digits) {
    Ok(v) -> Ok(#(sign * v, end))
    Error(_) -> Error(Nil)
  }
}

fn read_signed_int(s: String, pos: Int) -> #(Int, Int) {
  case at(s, pos) {
    "+" -> {
      let #(d, e) = read_digits(s, pos + 1, "")
      #(unwrap_int(d), e)
    }
    "-" -> {
      let #(d, e) = read_digits(s, pos + 1, "")
      #(0 - unwrap_int(d), e)
    }
    _ -> {
      let #(d, e) = read_digits(s, pos, "")
      #(unwrap_int(d), e)
    }
  }
}

fn read_digits(s: String, pos: Int, acc: String) -> #(String, Int) {
  case at(s, pos) {
    c ->
      case is_digit(c) {
        True -> read_digits(s, pos + 1, acc <> c)
        False -> #(acc, pos)
      }
  }
}

// --- recursive-descent parser ---

fn parse_expression(
  tokens: List(Token),
) -> Result(#(Expr, List(Token)), UcumError) {
  case tokens {
    // Leading '/' → reciprocal of the following product.
    [TSlash, ..rest] ->
      case parse_product(rest) {
        Ok(#(p, rest2)) -> parse_quotient_tail(Quotient(Numeric(1.0), p), rest2)
        Error(e) -> Error(e)
      }
    _ ->
      case parse_product(tokens) {
        Ok(#(p, rest)) -> parse_quotient_tail(p, rest)
        Error(e) -> Error(e)
      }
  }
}

fn parse_quotient_tail(
  left: Expr,
  tokens: List(Token),
) -> Result(#(Expr, List(Token)), UcumError) {
  case tokens {
    [TSlash, ..rest] ->
      case parse_product(rest) {
        Ok(#(p, rest2)) -> parse_quotient_tail(Quotient(left, p), rest2)
        Error(e) -> Error(e)
      }
    _ -> Ok(#(left, tokens))
  }
}

fn parse_product(
  tokens: List(Token),
) -> Result(#(Expr, List(Token)), UcumError) {
  case parse_factor(tokens) {
    Ok(#(first, rest)) -> parse_product_tail([first], rest)
    Error(e) -> Error(e)
  }
}

fn parse_product_tail(
  factors: List(Factor),
  tokens: List(Token),
) -> Result(#(Expr, List(Token)), UcumError) {
  case tokens {
    [TDot, ..rest] ->
      case parse_factor(rest) {
        Ok(#(f, rest2)) -> parse_product_tail([f, ..factors], rest2)
        Error(e) -> Error(e)
      }
    // Adjacency (implicit product) — another factor begins.
    [TSymbol(_), ..] | [TLParen, ..] | [TNumber(_), ..] ->
      case parse_factor(tokens) {
        Ok(#(f, rest2)) -> parse_product_tail([f, ..factors], rest2)
        Error(e) -> Error(e)
      }
    _ -> Ok(#(Product(list.reverse(factors)), tokens))
  }
}

fn parse_factor(
  tokens: List(Token),
) -> Result(#(Factor, List(Token)), UcumError) {
  case parse_base(tokens) {
    Ok(#(base, rest)) ->
      case rest {
        // Explicit exponent operator.
        [TCaret, TNumber(n), ..rest2] ->
          Ok(#(Factor(base, float.round(n)), rest2))
        // Implicit exponent (a number token following the base).
        [TNumber(n), ..rest2] -> Ok(#(Factor(base, float.round(n)), rest2))
        _ -> Ok(#(Factor(base, 1), rest))
      }
    Error(e) -> Error(e)
  }
}

fn parse_base(tokens: List(Token)) -> Result(#(Expr, List(Token)), UcumError) {
  case tokens {
    [TSymbol(s), ..rest] -> Ok(#(Symbol(s), rest))
    [TNumber(n), ..rest] -> Ok(#(Numeric(n), rest))
    [TLParen, ..rest] ->
      case parse_expression(rest) {
        Ok(#(e, [TRParen, ..rest2])) -> Ok(#(e, rest2))
        Ok(_) -> Error(ParseError("missing closing parenthesis"))
        Error(e) -> Error(e)
      }
    _ -> Error(ParseError("expected a unit, number or ("))
  }
}

// --- char helpers ---

fn at(s: String, pos: Int) -> String {
  string.slice(s, pos, 1)
}

fn slice(s: String, pos: Int, len: Int) -> String {
  string.slice(s, pos, len)
}

fn index_of(s: String, needle: String, from: Int) -> Int {
  case at(s, from) {
    "" -> from
    c ->
      case c == needle {
        True -> from
        False -> index_of(s, needle, from + 1)
      }
  }
}

fn is_digit(c: String) -> Bool {
  case c {
    "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" -> True
    _ -> False
  }
}

fn is_symbol_char(c: String) -> Bool {
  case c {
    "" -> False
    "." | "/" | "^" | "(" | ")" | "{" | "}" | " " | "*" | "+" | "-" -> False
    _ ->
      case is_digit(c) {
        True -> False
        False -> True
      }
  }
}

fn unwrap_int(s: String) -> Int {
  case int.parse(s) {
    Ok(v) -> v
    Error(_) -> 0
  }
}

fn pow10(exp: Int) -> Float {
  case float.power(10.0, int.to_float(exp)) {
    Ok(v) -> v
    Error(_) -> 1.0
  }
}
