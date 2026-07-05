//// Registry codegen: reads data/ucum-essence.xml and writes
//// src/reef_ucum/registry.gleam. The emitted table is raw (each unit keeps its
//// definition factor + reference-unit expression); canonicalization to base
//// dimensions is done at runtime by the evaluator.
////
//// Run from the package root:  gleam run -m ucum_codegen

import gleam/int
import gleam/list
import gleam/string
import simplifile

pub fn main() {
  let assert Ok(xml) = simplifile.read("data/ucum-essence.xml")
  let lines = string.split(xml, "\n")

  let #(prefixes, bases, units) = parse(lines, [], [], [], NoCtx)
  let out =
    render(list.reverse(prefixes), list.reverse(bases), list.reverse(units))
  let assert Ok(_) = simplifile.write("src/reef_ucum/registry.gleam", out)

  echo "prefixes=" <> int.to_string(list.length(prefixes))
  echo "bases=" <> int.to_string(list.length(bases))
  echo "units=" <> int.to_string(list.length(units))
}

type PrefixRow {
  PrefixRow(code: String, magnitude: String)
}

type BaseRow {
  BaseRow(code: String, dim: String)
}

type UnitRow {
  UnitRow(
    code: String,
    factor: String,
    ref_unit: String,
    special: Bool,
    metric: Bool,
    fn_name: String,
    name: String,
    property: String,
  )
}

type Ctx {
  NoCtx
  InPrefix(code: String)
  InUnit(
    code: String,
    metric: Bool,
    factor: String,
    ref_unit: String,
    fn_name: String,
    name: String,
    property: String,
  )
}

fn parse(
  lines: List(String),
  prefixes: List(PrefixRow),
  bases: List(BaseRow),
  units: List(UnitRow),
  ctx: Ctx,
) -> #(List(PrefixRow), List(BaseRow), List(UnitRow)) {
  case lines {
    [] -> #(prefixes, bases, units)
    [line, ..rest] -> {
      let t = string.trim(line)
      case
        contains(t, "<prefix Code="),
        contains(t, "<base-unit Code="),
        contains(t, "<unit Code=")
      {
        True, _, _ ->
          parse(rest, prefixes, bases, units, InPrefix(attr(t, "Code")))
        _, True, _ ->
          parse(
            rest,
            prefixes,
            [BaseRow(attr(t, "Code"), attr(t, "dim")), ..bases],
            units,
            NoCtx,
          )
        _, _, True ->
          parse(
            rest,
            prefixes,
            bases,
            units,
            InUnit(
              attr(t, "Code"),
              attr(t, "isMetric") == "yes",
              "1",
              "",
              "",
              "",
              "",
            ),
          )
        _, _, _ -> handle_body(t, rest, prefixes, bases, units, ctx)
      }
    }
  }
}

fn handle_body(
  t: String,
  rest: List(String),
  prefixes: List(PrefixRow),
  bases: List(BaseRow),
  units: List(UnitRow),
  ctx: Ctx,
) -> #(List(PrefixRow), List(BaseRow), List(UnitRow)) {
  case ctx {
    InPrefix(code) ->
      case contains(t, "<value value=") {
        True ->
          parse(
            rest,
            [PrefixRow(code, attr(t, "value")), ..prefixes],
            bases,
            units,
            NoCtx,
          )
        False -> parse(rest, prefixes, bases, units, ctx)
      }

    InUnit(code, metric, factor, ref_unit, fn_name, name, property) ->
      case
        contains(t, "<function name="),
        contains(t, "<value ") && contains(t, "Unit="),
        contains(t, "</unit>")
      {
        True, _, _ ->
          parse(
            rest,
            prefixes,
            bases,
            units,
            InUnit(
              code,
              metric,
              attr(t, "value"),
              attr(t, "Unit"),
              attr(t, "name"),
              name,
              property,
            ),
          )
        _, True, _ ->
          parse(
            rest,
            prefixes,
            bases,
            units,
            InUnit(
              code,
              metric,
              value_or(t, "value", "1"),
              attr(t, "Unit"),
              fn_name,
              name,
              property,
            ),
          )
        _, _, True ->
          parse(
            rest,
            prefixes,
            bases,
            [
              UnitRow(
                code,
                factor,
                ref_unit,
                fn_name != "",
                metric,
                fn_name,
                name,
                property,
              ),
              ..units
            ],
            NoCtx,
          )
        _, _, _ -> {
          let name2 = case contains(t, "<name>") && name == "" {
            True -> tag_text(t)
            False -> name
          }
          let prop2 = case contains(t, "<property>") && property == "" {
            True -> tag_text(t)
            False -> property
          }
          parse(
            rest,
            prefixes,
            bases,
            units,
            InUnit(code, metric, factor, ref_unit, fn_name, name2, prop2),
          )
        }
      }

    NoCtx -> parse(rest, prefixes, bases, units, ctx)
  }
}

/// Text inside a simple element line: `<name>pound</name>` -> `pound`.
fn tag_text(line: String) -> String {
  case string.split_once(line, ">") {
    Ok(#(_, after)) ->
      case string.split_once(after, "<") {
        Ok(#(text, _)) -> text
        Error(_) -> ""
      }
    Error(_) -> ""
  }
}

// --- attribute extraction ---

fn contains(s: String, sub: String) -> Bool {
  string.contains(s, sub)
}

/// Value of `name="..."` in a tag line, or "" if absent.
fn attr(line: String, name: String) -> String {
  case string.split_once(line, name <> "=\"") {
    Error(_) -> ""
    Ok(#(_, after)) ->
      case string.split_once(after, "\"") {
        Ok(#(v, _)) -> v
        Error(_) -> ""
      }
  }
}

fn value_or(line: String, name: String, default: String) -> String {
  case attr(line, name) {
    "" -> default
    v -> v
  }
}

// --- rendering ---

fn render(
  prefixes: List(PrefixRow),
  bases: List(BaseRow),
  units: List(UnitRow),
) -> String {
  let header =
    "//// UCUM registry — generated from data/ucum-essence.xml by src/ucum_codegen.gleam.\n//// Do not edit by hand; regenerate with:  gleam run -m ucum_codegen\n\npub type Prefix {\n  Prefix(code: String, magnitude: Float)\n}\n\npub type BaseUnit {\n  BaseUnit(code: String, dim: String)\n}\n\npub type UnitDef {\n  UnitDef(\n    code: String,\n    factor: Float,\n    ref_unit: String,\n    is_special: Bool,\n    is_metric: Bool,\n    special_fn: String,\n    name: String,\n    property: String,\n  )\n}\n\n"

  let pfx =
    "pub fn prefixes() -> List(Prefix) {\n  [\n"
    <> string.concat(
      list.map(prefixes, fn(p) {
        "    Prefix(" <> gstr(p.code) <> ", " <> gfloat(p.magnitude) <> "),\n"
      }),
    )
    <> "  ]\n}\n\n"

  let bse =
    "pub fn base_units() -> List(BaseUnit) {\n  [\n"
    <> string.concat(
      list.map(bases, fn(b) {
        "    BaseUnit(" <> gstr(b.code) <> ", " <> gstr(b.dim) <> "),\n"
      }),
    )
    <> "  ]\n}\n\n"

  let uns =
    "pub fn units() -> List(UnitDef) {\n  [\n"
    <> string.concat(
      list.map(units, fn(u) {
        "    UnitDef("
        <> gstr(u.code)
        <> ", "
        <> gfloat(u.factor)
        <> ", "
        <> gstr(u.ref_unit)
        <> ", "
        <> gbool(u.special)
        <> ", "
        <> gbool(u.metric)
        <> ", "
        <> gstr(u.fn_name)
        <> ", "
        <> gstr(u.name)
        <> ", "
        <> gstr(u.property)
        <> "),\n"
      }),
    )
    <> "  ]\n}\n"

  header <> pfx <> bse <> uns
}

fn gstr(s: String) -> String {
  "\"" <> string.replace(string.replace(s, "\\", "\\\\"), "\"", "\\\"") <> "\""
}

fn gbool(b: Bool) -> String {
  case b {
    True -> "True"
    False -> "False"
  }
}

/// Normalize a numeric string into a Gleam float literal (`1.0e24`, `7000.0`).
fn gfloat(s: String) -> String {
  let s = string.lowercase(string.trim(s))
  case string.split_once(s, "e") {
    Ok(#(mant, exp)) -> ensure_dot(mant) <> "e" <> norm_exp(exp)
    Error(_) -> ensure_dot(s)
  }
}

fn ensure_dot(m: String) -> String {
  let m = case m {
    "" -> "1"
    _ -> m
  }
  case string.contains(m, ".") {
    True -> m
    False -> m <> ".0"
  }
}

fn norm_exp(exp: String) -> String {
  case int.parse(exp) {
    Ok(n) -> int.to_string(n)
    Error(_) -> "0"
  }
}
