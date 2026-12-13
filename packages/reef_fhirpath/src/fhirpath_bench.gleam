//// Micro-benchmarks for the FHIRPath engine. Run:  gleam run -m fhirpath_bench
////
//// Reports per-op latency and throughput for the three pipeline stages
//// (tokenize, parse, evaluate) across a spread of representative expressions,
//// so we can see where time goes and track regressions.

import gleam/float
import gleam/int
import gleam/io
import gleam/string
import reef_fhirpath
import reef_fhirpath/json as fjson
import reef_fhirpath/value.{type FhirValue}

@external(erlang, "fhirpath_ffi", "now_us")
fn now_us() -> Int

const patient_json = "{
  \"resourceType\": \"Patient\",
  \"id\": \"example\",
  \"active\": true,
  \"name\": [
    {\"use\": \"official\", \"family\": \"Chalmers\", \"given\": [\"Peter\", \"James\"]},
    {\"use\": \"usual\", \"given\": [\"Jim\"]},
    {\"use\": \"maiden\", \"family\": \"Windsor\", \"given\": [\"Peter\", \"James\"]}
  ],
  \"telecom\": [
    {\"system\": \"phone\", \"value\": \"(03) 5555 6473\", \"use\": \"work\"},
    {\"system\": \"email\", \"value\": \"p.chalmers@example.com\"}
  ],
  \"gender\": \"male\",
  \"birthDate\": \"1974-12-25\"
}"

// A spread from trivial to navigation- and function-heavy.
const expressions = [
  #("literal arith ", "(1 + 2 * 3) > 5 and 4.0 < 10"),
  #("simple path   ", "Patient.name.given"),
  #("where filter  ", "Patient.name.where(use = 'official').given"),
  #(
    "nested funcs  ",
    "Patient.telecom.where(system = 'phone').value.substring(0, 4)",
  ),
  #("collection ops", "Patient.name.given.distinct().count() > 1"),
  #(
    "string funcs  ",
    "'hello world'.upper().replace('WORLD', 'there').length()",
  ),
]

pub fn main() {
  let data = load_patient()
  let n = 50_000

  io.println(
    "FHIRPath engine micro-benchmarks (" <> int.to_string(n) <> " ops/case)\n",
  )
  io.println(
    pad("expression", 16)
    <> pad("tokenize", 12)
    <> pad("parse", 12)
    <> pad("evaluate", 12),
  )
  io.println(string.repeat("-", 52))

  each(expressions, fn(pair) {
    let #(label, expr) = pair
    let tok =
      bench(n, fn() {
        let _ = reef_fhirpath.tokenize(expr)
        Nil
      })
    let par =
      bench(n, fn() {
        let _ = reef_fhirpath.parse(expr)
        Nil
      })
    let ev =
      bench(n, fn() {
        let _ = reef_fhirpath.evaluate(expr, data)
        Nil
      })
    io.println(
      pad(label, 16) <> pad(us(tok), 12) <> pad(us(par), 12) <> pad(us(ev), 12),
    )
  })
  io.println("\n(parse includes tokenize; evaluate includes both.)")
}

fn load_patient() -> FhirValue {
  case fjson.parse(patient_json) {
    Ok(v) -> v
    Error(_) -> value.Empty
  }
}

/// Return average microseconds per op.
fn bench(n: Int, op: fn() -> Nil) -> Float {
  loop(1000, op)
  let start = now_us()
  loop(n, op)
  let elapsed = now_us() - start
  int.to_float(elapsed) /. int.to_float(n)
}

fn us(per_op: Float) -> String {
  float.to_string(round2(per_op)) <> "us"
}

fn round2(f: Float) -> Float {
  int.to_float(float.round(f *. 100.0)) /. 100.0
}

fn loop(n: Int, op: fn() -> Nil) -> Nil {
  case n {
    0 -> Nil
    _ -> {
      op()
      loop(n - 1, op)
    }
  }
}

fn each(items: List(a), f: fn(a) -> Nil) -> Nil {
  case items {
    [] -> Nil
    [x, ..rest] -> {
      f(x)
      each(rest, f)
    }
  }
}

fn pad(s: String, width: Int) -> String {
  case width - string.length(s) {
    diff if diff > 0 -> s <> string.repeat(" ", diff)
    _ -> s <> " "
  }
}
