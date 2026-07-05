//// A pragmatic semantic-version parser and range matcher, enough to resolve
//// the version specs FHIR package installs use: exact (`4.0.1`), caret
//// (`^1.2.3`), tilde (`~1.2`), comparators (`>=1.0.0`, `<2.0.0`), x-ranges
//// (`1.2.x`, `1.x`) and wildcard (`*`).

import gleam/int
import gleam/list
import gleam/order.{type Order, Eq, Gt, Lt}
import gleam/string

pub type Version {
  Version(major: Int, minor: Int, patch: Int, pre: String)
}

/// Parse a version string like `1.2.3` or `1.0.0-ballot`. Missing components
/// default to 0.
pub fn parse(s: String) -> Result(Version, Nil) {
  let #(core, pre) = case string.split_once(s, "-") {
    Ok(#(c, p)) -> #(c, p)
    Error(_) -> #(s, "")
  }
  case string.split(core, ".") {
    [maj] -> build(maj, "0", "0", pre)
    [maj, min] -> build(maj, min, "0", pre)
    [maj, min, pat, ..] -> build(maj, min, pat, pre)
    [] -> Error(Nil)
  }
}

fn build(
  maj: String,
  min: String,
  pat: String,
  pre: String,
) -> Result(Version, Nil) {
  case int.parse(maj), int.parse(min), int.parse(digits(pat)) {
    Ok(a), Ok(b), Ok(c) -> Ok(Version(a, b, c, pre))
    _, _, _ -> Error(Nil)
  }
}

fn digits(s: String) -> String {
  s
  |> string.to_graphemes
  |> list.take_while(is_digit)
  |> string.concat
}

fn is_digit(c: String) -> Bool {
  case c {
    "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" -> True
    _ -> False
  }
}

/// Compare two versions (a release outranks its own pre-releases).
pub fn compare(a: Version, b: Version) -> Order {
  case int.compare(a.major, b.major) {
    Eq ->
      case int.compare(a.minor, b.minor) {
        Eq ->
          case int.compare(a.patch, b.patch) {
            Eq -> compare_pre(a.pre, b.pre)
            other -> other
          }
        other -> other
      }
    other -> other
  }
}

fn compare_pre(a: String, b: String) -> Order {
  case a, b {
    "", "" -> Eq
    "", _ -> Gt
    _, "" -> Lt
    _, _ -> string.compare(a, b)
  }
}

/// Does `version` satisfy `range`? Supports `*`/`x`, exact, `^`, `~`, and the
/// comparators `>= > <= <` (optionally space-separated for an AND range).
pub fn satisfies(version: Version, range: String) -> Bool {
  let range = string.trim(range)
  case range {
    "" | "*" | "x" | "latest" -> True
    _ ->
      case string.starts_with(range, "^") {
        True -> in_caret(version, string.drop_start(range, 1))
        False ->
          case string.starts_with(range, "~") {
            True -> in_tilde(version, string.drop_start(range, 1))
            False -> comparators(version, range)
          }
      }
  }
}

fn comparators(version: Version, range: String) -> Bool {
  string.split(range, " ")
  |> list.filter(fn(c) { c != "" })
  |> list.all(fn(c) { one_comparator(version, c) })
}

fn one_comparator(version: Version, c: String) -> Bool {
  case op_split(c) {
    #(">=", v) -> ge(version, v)
    #(">", v) -> gt(version, v)
    #("<=", v) -> le(version, v)
    #("<", v) -> lt(version, v)
    #("=", v) -> exact_or_xrange(version, v)
    #("", v) -> exact_or_xrange(version, v)
    #(_, v) -> exact_or_xrange(version, v)
  }
}

fn op_split(c: String) -> #(String, String) {
  case c {
    ">=" <> rest -> #(">=", rest)
    "<=" <> rest -> #("<=", rest)
    ">" <> rest -> #(">", rest)
    "<" <> rest -> #("<", rest)
    "=" <> rest -> #("=", rest)
    _ -> #("", c)
  }
}

/// An exact match, or an x-range like `1.2.x` / `1.x`.
fn exact_or_xrange(version: Version, spec: String) -> Bool {
  case string.contains(spec, "x") || string.contains(spec, "X") {
    True -> in_xrange(version, spec)
    False ->
      case parse(spec) {
        Ok(v) -> compare(version, v) == Eq
        Error(_) -> False
      }
  }
}

fn in_xrange(version: Version, spec: String) -> Bool {
  case string.split(string.replace(spec, "X", "x"), ".") {
    ["x", ..] -> True
    [maj, "x", ..] -> int_eq(version.major, maj)
    [maj] -> int_eq(version.major, maj)
    [maj, min, "x", ..] ->
      int_eq(version.major, maj) && int_eq(version.minor, min)
    [maj, min] -> int_eq(version.major, maj) && int_eq(version.minor, min)
    _ -> False
  }
}

fn int_eq(n: Int, s: String) -> Bool {
  case int.parse(s) {
    Ok(v) -> n == v
    Error(_) -> False
  }
}

/// `^1.2.3` -> >=1.2.3 <2.0.0  (major-pinned; for 0.x, minor-pinned).
fn in_caret(version: Version, base: String) -> Bool {
  case parse(base) {
    Ok(v) ->
      ge(version, base)
      && case v.major {
        0 ->
          case v.minor {
            0 -> version.major == 0 && version.minor == 0
            _ -> version.major == 0 && version.minor == v.minor
          }
        _ -> version.major == v.major
      }
    Error(_) -> False
  }
}

/// `~1.2.3` -> >=1.2.3 <1.3.0; `~1.2` -> >=1.2.0 <1.3.0; `~1` -> >=1.0.0 <2.0.0.
fn in_tilde(version: Version, base: String) -> Bool {
  case parse(base) {
    Ok(v) ->
      ge(version, base)
      && case string.split(base, ".") {
        [_] -> version.major == v.major
        _ -> version.major == v.major && version.minor == v.minor
      }
    Error(_) -> False
  }
}

fn ge(v: Version, s: String) -> Bool {
  cmp(v, s, [Gt, Eq])
}

fn gt(v: Version, s: String) -> Bool {
  cmp(v, s, [Gt])
}

fn le(v: Version, s: String) -> Bool {
  cmp(v, s, [Lt, Eq])
}

fn lt(v: Version, s: String) -> Bool {
  cmp(v, s, [Lt])
}

fn cmp(v: Version, s: String, accept: List(Order)) -> Bool {
  case parse(s) {
    Ok(target) -> list.contains(accept, compare(v, target))
    Error(_) -> False
  }
}

/// The highest version in `versions` satisfying `range`, if any.
pub fn best_match(
  versions: List(String),
  range: String,
) -> Result(String, Nil) {
  versions
  |> list.filter_map(fn(s) {
    case parse(s) {
      Ok(v) -> Ok(#(s, v))
      Error(_) -> Error(Nil)
    }
  })
  |> list.filter(fn(pair) { satisfies(pair.1, range) })
  |> list.sort(fn(a, b) { compare(b.1, a.1) })
  |> list.first
  |> result_map(fn(pair) { pair.0 })
}

fn result_map(r: Result(a, e), f: fn(a) -> b) -> Result(b, e) {
  case r {
    Ok(v) -> Ok(f(v))
    Error(e) -> Error(e)
  }
}
