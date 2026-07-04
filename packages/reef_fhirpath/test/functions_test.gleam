import gleeunit/should
import reef_fhirpath
import reef_fhirpath/json
import reef_fhirpath/value

/// Evaluate an expression over an inline Patient with two names. Exercises the
/// full parse -> evaluate path including method calls and lambda functions.
fn eval(expr: String) {
  let assert Ok(data) =
    json.parse(
      "{\"resourceType\":\"Patient\",\"name\":["
      <> "{\"use\":\"official\",\"given\":[\"Al\",\"Bo\"]},"
      <> "{\"use\":\"nickname\",\"given\":[\"Ali\"]}]}",
    )
  reef_fhirpath.evaluate(expr, data)
}

fn strings(items: List(String)) {
  list_map(items, value.String)
}

fn list_map(items: List(a), f: fn(a) -> b) -> List(b) {
  case items {
    [] -> []
    [x, ..rest] -> [f(x), ..list_map(rest, f)]
  }
}

pub fn count_test() {
  eval("name.count()") |> should.be_ok |> should.equal([value.Integer(2)])
  eval("name.given.count()") |> should.be_ok |> should.equal([value.Integer(3)])
}

pub fn exists_test() {
  eval("name.exists()") |> should.be_ok |> should.equal([value.Boolean(True)])
  eval("name.exists(use = 'nickname')")
  |> should.be_ok
  |> should.equal([value.Boolean(True)])
}

pub fn where_test() {
  // where() filters by a per-item criteria (lambda over $this)
  eval("name.where(use = 'official').given")
  |> should.be_ok
  |> should.equal(strings(["Al", "Bo"]))
}

pub fn select_test() {
  eval("name.select(use)")
  |> should.be_ok
  |> should.equal(strings(["official", "nickname"]))
}

pub fn first_last_tail_test() {
  eval("name.first().use")
  |> should.be_ok
  |> should.equal(strings(["official"]))
  eval("name.last().use") |> should.be_ok |> should.equal(strings(["nickname"]))
  eval("name.given.tail()")
  |> should.be_ok
  |> should.equal(strings(["Bo", "Ali"]))
}

pub fn distinct_test() {
  eval("(1 | 2 | 2 | 3).distinct().count()")
  |> should.be_ok
  |> should.equal([value.Integer(3)])
}

pub fn all_test() {
  eval("name.all(use.exists())")
  |> should.be_ok
  |> should.equal([value.Boolean(True)])
}

// --- string functions ---

pub fn string_fns_test() {
  eval("name.given.first().length()")
  |> should.be_ok
  |> should.equal([value.Integer(2)])
  eval("name.given.first().upper()")
  |> should.be_ok
  |> should.equal(strings(["AL"]))
  eval("name.given.first().lower()")
  |> should.be_ok
  |> should.equal(strings(["al"]))
}

pub fn string_literal_fns_test() {
  eval("'Alexander'.substring(0, 4)")
  |> should.be_ok
  |> should.equal(strings(["Alex"]))
  eval("'Alexander'.substring(4)")
  |> should.be_ok
  |> should.equal(strings(["ander"]))
  eval("'Alexander'.startsWith('Alex')")
  |> should.be_ok
  |> should.equal([value.Boolean(True)])
  eval("'Alexander'.endsWith('der')")
  |> should.be_ok
  |> should.equal([value.Boolean(True)])
  eval("'Alexander'.contains('xan')")
  |> should.be_ok
  |> should.equal([value.Boolean(True)])
  eval("'Alexander'.indexOf('x')")
  |> should.be_ok
  |> should.equal([value.Integer(3)])
  eval("'a-b-c'.replace('-', '_')")
  |> should.be_ok
  |> should.equal(strings(["a_b_c"]))
  eval("'2020-01-01'.matches('^[0-9]{4}')")
  |> should.be_ok
  |> should.equal([value.Boolean(True)])
}

// --- math functions ---

pub fn math_fns_test() {
  eval("(-5).abs()") |> should.be_ok |> should.equal([value.Integer(5)])
  eval("(2.7).ceiling()") |> should.be_ok |> should.equal([value.Integer(3)])
  eval("(2.7).floor()") |> should.be_ok |> should.equal([value.Integer(2)])
  eval("(3.14159).round(2)")
  |> should.be_ok
  |> should.equal([value.Decimal(3.14)])
  eval("(9.0).sqrt()") |> should.be_ok |> should.equal([value.Decimal(3.0)])
  eval("(2).power(10)")
  |> should.be_ok
  |> should.equal([value.Decimal(1024.0)])
}
