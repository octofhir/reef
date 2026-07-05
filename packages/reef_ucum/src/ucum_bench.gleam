//// Micro-benchmarks for the UCUM engine. Run:  gleam run -m ucum_bench
////
//// Reports throughput (ops/sec) and per-op latency for the hot paths: parsing,
//// full canonicalization, and value conversion.

import gleam/float
import gleam/int
import gleam/io
import reef_ucum
import reef_ucum/engine
import reef_ucum/parser

@external(erlang, "ucum_ffi", "now_us")
fn now_us() -> Int

pub fn main() {
  let u = reef_ucum.new()
  let reg = u.registry
  let n = 100_000

  bench("parse    kg.m/s2", n, fn() {
    let _ = parser.parse("kg.m/s2")
    Nil
  })
  bench("analyse  kg.m/s2", n, fn() {
    let _ = engine.analyse(reg, "kg.m/s2")
    Nil
  })
  bench("analyse  [lb_av]", n, fn() {
    let _ = engine.analyse(reg, "[lb_av]")
    Nil
  })
  bench("convert  mm->m  ", n, fn() {
    let _ = reef_ucum.convert(u, 6.3, "mm", "m")
    Nil
  })
  bench("convert  g->mg  ", n, fn() {
    let _ = reef_ucum.convert(u, 4.0, "g", "mg")
    Nil
  })
}

fn bench(label: String, n: Int, op: fn() -> Nil) {
  // Warm up.
  loop(1000, op)
  let start = now_us()
  loop(n, op)
  let elapsed = now_us() - start
  let per_op = int.to_float(elapsed) /. int.to_float(n)
  let ops_per_sec = case per_op >. 0.0 {
    True -> 1_000_000.0 /. per_op
    False -> 0.0
  }
  io.println(
    label
    <> "  "
    <> pad(float.to_string(per_op), 8)
    <> " us/op   "
    <> pad(int.to_string(float.round(ops_per_sec)), 10)
    <> " ops/sec",
  )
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

fn pad(s: String, width: Int) -> String {
  case width - string_length(s) {
    diff if diff > 0 -> string_repeat(" ", diff) <> s
    _ -> s
  }
}

@external(erlang, "string", "length")
fn string_length(s: String) -> Int

fn string_repeat(s: String, n: Int) -> String {
  case n {
    0 -> ""
    _ -> s <> string_repeat(s, n - 1)
  }
}
