//// reef — FHIR toolkit CLI.
////
//// M1 wires the two commands backed by the working FHIRPath core:
////   reef parse <expr> [--ast|--tokens]      inspect a FHIRPath expression
////   reef fhirpath <expr> <file> | --data J  evaluate over a FHIR resource
//// Remaining toolkit commands (validate, package, fsh, cql, ...) are on the
//// roadmap in PLAN.md and print a not-yet-implemented notice.

import argv
import gleam/io
import gleam/list
import gleam/string
import reef_fhirpath
import reef_fhirpath/json
import reef_fhirpath/value.{type FhirValue}
import simplifile

pub fn main() {
  case argv.load().arguments {
    ["parse", "--tokens", expr] -> cmd_tokens(expr)
    ["parse", "--ast", expr] -> cmd_ast(expr)
    ["parse", expr] -> cmd_ast(expr)

    ["fhirpath", expr, "--data", data] -> eval(expr, data)
    ["fhirpath", expr, file] -> eval_file(expr, file)

    ["validate", ..]
    | ["package", ..]
    | ["fsh", ..]
    | ["cql", ..]
    | ["sof", ..] -> not_yet(argv.load().arguments)

    [] | ["help"] | ["--help"] | ["-h"] -> print_help()
    other -> {
      io.println("reef: unknown command: " <> string.join(other, " "))
      io.println("")
      print_help()
    }
  }
}

fn cmd_ast(expr: String) {
  case reef_fhirpath.parse(expr) {
    Ok(ast) -> io.println(string.inspect(ast))
    Error(e) -> fail("parse error: " <> string.inspect(e))
  }
}

fn cmd_tokens(expr: String) {
  case reef_fhirpath.tokenize(expr) {
    Ok(tokens) -> io.println(string.inspect(tokens))
    Error(e) -> fail("tokenize error: " <> string.inspect(e))
  }
}

fn eval_file(expr: String, file: String) {
  case simplifile.read(file) {
    Ok(contents) -> eval(expr, contents)
    Error(e) -> fail("cannot read " <> file <> ": " <> string.inspect(e))
  }
}

fn eval(expr: String, data: String) {
  case json.parse(data) {
    Error(e) -> fail(e)
    Ok(resource) ->
      case reef_fhirpath.evaluate(expr, resource) {
        Ok(collection) ->
          collection
          |> list.map(format_value)
          |> string.join("\n")
          |> io.println
        Error(e) -> fail("evaluation error: " <> string.inspect(e))
      }
  }
}

fn format_value(v: FhirValue) -> String {
  case v {
    value.Boolean(b) ->
      case b {
        True -> "true"
        False -> "false"
      }
    value.String(s) -> s
    value.Integer(i) -> string.inspect(i)
    value.Decimal(f) -> string.inspect(f)
    value.Date(s) | value.DateTime(s) | value.Time(s) -> s
    value.Quantity(n, unit) -> string.inspect(n) <> " '" <> unit <> "'"
    other -> string.inspect(other)
  }
}

fn not_yet(args: List(String)) {
  io.println(
    "reef " <> string.join(args, " ") <> ": not implemented yet — see PLAN.md",
  )
}

fn fail(message: String) {
  io.println_error("error: " <> message)
}

fn print_help() {
  io.println(
    "reef — a FHIR toolkit, built in Gleam

USAGE:
  reef <command> [args]

COMMANDS:
  parse <expr>              Show the AST of a FHIRPath expression
  parse --tokens <expr>     Show the token stream of a FHIRPath expression
  fhirpath <expr> <file>    Evaluate a FHIRPath expression over a FHIR JSON file
  fhirpath <expr> --data J  Evaluate over an inline JSON string
  help                      Show this help

ROADMAP (not implemented yet — see PLAN.md):
  validate, package, fsh, cql, sof",
  )
}
