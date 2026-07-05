//// FHIRPath conformance runner.
////
//// Loads the official test suites in a directory (each a JSON file of
//// `{ name, description, source, tests: [...] }`), evaluates every test's
//// expression against its input resource, and compares the result to the
//// expected output. Prints a per-suite and overall pass/fail summary plus a
//// sample of failures, so we can measure fhirpath-rs parity and triage.

import gleam/dynamic/decode
import gleam/float
import gleam/int
import gleam/io
import gleam/json
import gleam/list
import gleam/option.{type Option}
import gleam/string
import reef_canonical/config
import reef_fhirpath
import reef_fhirpath/json as fjson
import reef_fhirpath/model.{type ModelProvider}
import reef_fhirpath/value.{type FhirValue}
import reef_schema/model_provider
import simplifile

pub type TestCase {
  TestCase(
    name: String,
    expression: String,
    inputfile: Option(String),
    inline_input: Option(FhirValue),
    expected: List(String),
    has_complex_expected: Bool,
    expect_error: Bool,
  )
}

type Outcome {
  Pass
  Fail(detail: String)
  Skip
}

type Tally {
  Tally(pass: Int, fail: Int, skip: Int)
}

/// Run every `*.json` suite under `dir`, printing a summary. `dir/input/` holds
/// the referenced input resources.
pub fn run(dir: String) -> Nil {
  case simplifile.read_directory(dir) {
    Error(_) -> println("conformance: cannot read directory " <> dir)
    Ok(entries) -> {
      let suites =
        entries
        |> list.filter(fn(f) { string.ends_with(f, ".json") })
        |> list.sort(string.compare)

      let provider = load_provider()

      let total =
        list.fold(suites, Tally(0, 0, 0), fn(acc, suite) {
          let t = run_suite(dir, suite, provider)
          Tally(acc.pass + t.pass, acc.fail + t.fail, acc.skip + t.skip)
        })

      println("")
      println(
        "TOTAL: "
        <> int.to_string(total.pass)
        <> " passed, "
        <> int.to_string(total.fail)
        <> " failed, "
        <> int.to_string(total.skip)
        <> " skipped  ("
        <> pct(total.pass, total.pass + total.fail)
        <> " of runnable)",
      )
    }
  }
}

fn run_suite(dir: String, suite: String, provider: ModelProvider) -> Tally {
  let path = dir <> "/" <> suite
  case simplifile.read(path) {
    Error(_) -> Tally(0, 0, 0)
    Ok(text) ->
      case json.parse(text, suite_decoder()) {
        Error(_) -> {
          println("  " <> suite <> ": <could not parse suite>")
          Tally(0, 0, 0)
        }
        Ok(tests) -> {
          let results =
            list.map(tests, fn(tc) { #(tc, run_case(dir, tc, provider)) })
          let tally =
            list.fold(results, Tally(0, 0, 0), fn(acc, r) {
              case r.1 {
                Pass -> Tally(acc.pass + 1, acc.fail, acc.skip)
                Fail(_) -> Tally(acc.pass, acc.fail + 1, acc.skip)
                Skip -> Tally(acc.pass, acc.fail, acc.skip + 1)
              }
            })
          maybe_report_suite(suite, tally, results)
          tally
        }
      }
  }
}

fn maybe_report_suite(
  suite: String,
  tally: Tally,
  results: List(#(TestCase, Outcome)),
) -> Nil {
  case tally.fail {
    0 -> Nil
    _ -> {
      println(
        pad(suite, 34)
        <> int.to_string(tally.pass)
        <> "/"
        <> int.to_string(tally.pass + tally.fail)
        <> " pass",
      )
      // Show up to 3 failures per suite.
      results
      |> list.filter_map(fn(r) {
        case r.1 {
          Fail(detail) -> Ok("      - " <> r.0.name <> ": " <> detail)
          _ -> Error(Nil)
        }
      })
      |> list.take(9999)
      |> list.each(println)
    }
  }
}

fn run_case(dir: String, tc: TestCase, provider: ModelProvider) -> Outcome {
  case tc.has_complex_expected {
    True -> Skip
    False -> {
      let resource = case tc.inline_input {
        option.Some(v) -> v
        option.None -> load_input(dir, tc.inputfile)
      }
      case
        reef_fhirpath.evaluate_with_model(tc.expression, resource, provider),
        tc.expect_error
      {
        Error(_), True -> Pass
        Ok(_), True -> Fail("expected an error")
        Error(e), False -> Fail("eval error: " <> truncate(string.inspect(e)))
        Ok(collection), False -> {
          let got = list.map(collection, norm_value)
          case got == tc.expected {
            True -> Pass
            False ->
              Fail(
                "expected "
                <> string.inspect(tc.expected)
                <> " got "
                <> string.inspect(got),
              )
          }
        }
      }
    }
  }
}

/// Build a FHIR R4 model provider from the installed core package, so
/// evaluation carries declared types. Falls back to the empty provider when
/// the package is not present.
fn load_provider() -> ModelProvider {
  let dir = sd_package_dir()
  case simplifile.read_directory(dir) {
    Error(_) -> model.empty()
    Ok(entries) -> {
      let sds =
        entries
        |> list.filter(fn(f) { string.starts_with(f, "StructureDefinition-") })
        |> list.filter_map(fn(f) {
          case simplifile.read(dir <> "/" <> f) {
            Ok(text) -> fjson.parse(text)
            Error(_) -> Error("read")
          }
        })
      println(
        "conformance: loaded "
        <> int.to_string(list.length(sds))
        <> " StructureDefinitions for model provider",
      )
      model_provider.build(sds)
    }
  }
}

fn sd_package_dir() -> String {
  config.default_cache_dir() <> "/hl7.fhir.r4.core#4.0.1/package"
}

fn load_input(dir: String, inputfile: Option(String)) -> FhirValue {
  case inputfile {
    option.None -> value.Empty
    option.Some(file) ->
      case simplifile.read(dir <> "/input/" <> file) {
        Ok(text) ->
          case fjson.parse(text) {
            Ok(v) -> v
            Error(_) -> value.Empty
          }
        Error(_) -> value.Empty
      }
  }
}

// --- normalisation ---

fn norm_value(v: FhirValue) -> String {
  case value.materialize(v) {
    value.Boolean(True) -> "true"
    value.Boolean(False) -> "false"
    value.String(s) -> s
    value.Integer(i) -> int.to_string(i)
    value.Decimal(f) -> norm_float(f)
    // The suite renders temporals as raw ISO strings (Date/DateTime with no
    // prefix; Time keeps its leading `T`, which is stored in the value).
    value.Date(s) | value.DateTime(s) | value.Time(s) -> s
    value.Quantity(f, u) -> norm_float(f) <> " '" <> u <> "'"
    other -> string.inspect(other)
  }
}

/// Render a float without a trailing `.0` when it is integral, so `3.0` and `3`
/// compare equal across the expected/actual boundary.
fn norm_float(f: Float) -> String {
  case f == int.to_float(float.truncate(f)) {
    True -> int.to_string(float.truncate(f))
    False -> float.to_string(f)
  }
}

// --- decoding the suite JSON ---

fn suite_decoder() -> decode.Decoder(List(TestCase)) {
  use tests <- decode.field("tests", decode.list(case_decoder()))
  decode.success(tests)
}

fn case_decoder() -> decode.Decoder(TestCase) {
  use name <- decode.optional_field("name", "", decode.string)
  use expression <- decode.field("expression", decode.string)
  use inputfile <- decode.optional_field(
    "inputfile",
    option.None,
    decode.optional(decode.string),
  )
  use inline_input <- decode.optional_field(
    "input",
    option.None,
    decode.optional(fjson.value_decoder()),
  )
  use expect_error <- decode.optional_field("expectError", False, decode.bool)
  use expected <- decode.optional_field(
    "expected",
    [],
    decode.list(expected_element_decoder()),
  )
  let has_complex = list.contains(expected, complex_marker)
  decode.success(TestCase(
    name: name,
    expression: expression,
    inputfile: inputfile,
    inline_input: inline_input,
    expected: expected,
    has_complex_expected: has_complex,
    expect_error: expect_error,
  ))
}

const complex_marker = "\u{0}complex"

/// Decode one expected element into its normalised string form.
fn expected_element_decoder() -> decode.Decoder(String) {
  decode.one_of(decode.bool |> decode.map(bool_str), [
    decode.int |> decode.map(int.to_string),
    decode.float |> decode.map(norm_float),
    decode.string,
    decode.success(complex_marker),
  ])
}

fn bool_str(b: Bool) -> String {
  case b {
    True -> "true"
    False -> "false"
  }
}

// --- small helpers ---

fn pct(n: Int, total: Int) -> String {
  case total {
    0 -> "n/a"
    _ -> int.to_string(n * 100 / total) <> "%"
  }
}

fn pad(s: String, width: Int) -> String {
  case width - string.length(s) {
    n if n > 0 -> "  " <> s <> string.repeat(" ", n)
    _ -> "  " <> s <> " "
  }
}

fn truncate(s: String) -> String {
  case string.length(s) > 80 {
    True -> string.slice(s, 0, 80) <> "…"
    False -> s
  }
}

fn println(s: String) -> Nil {
  io.println(s)
}
