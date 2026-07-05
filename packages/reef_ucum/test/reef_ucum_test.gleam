import gleam/float
import gleeunit
import gleeunit/should
import reef_ucum

pub fn main() {
  gleeunit.main()
}

fn close(a: Float, b: Float) -> Bool {
  float.absolute_value(a -. b)
  <. 0.0000001 *. { float.absolute_value(b) +. 1.0 }
}

pub fn convert_length_test() {
  let u = reef_ucum.new()
  let assert Ok(v) = reef_ucum.convert(u, 6.3, "mm", "m")
  should.be_true(close(v, 0.0063))
  let assert Ok(v2) = reef_ucum.convert(u, 6.3, "mm", "cm")
  should.be_true(close(v2, 0.63))
}

pub fn convert_mass_test() {
  let u = reef_ucum.new()
  let assert Ok(v) = reef_ucum.convert(u, 4.0, "g", "mg")
  should.be_true(close(v, 4000.0))
  // pound avoirdupois -> gram
  let assert Ok(v2) = reef_ucum.convert(u, 1.0, "[lb_av]", "g")
  should.be_true(close(v2, 453.59237))
}

pub fn compound_test() {
  let u = reef_ucum.new()
  // s.mm-1 -> s.m-1 scales by 1000
  let assert Ok(v) = reef_ucum.convert(u, 6.3, "s.mm-1", "s.m-1")
  should.be_true(close(v, 6300.0))
}

pub fn comparable_test() {
  let u = reef_ucum.new()
  reef_ucum.comparable(u, "g", "mg") |> should.equal(Ok(True))
  reef_ucum.comparable(u, "g", "m") |> should.equal(Ok(False))
  reef_ucum.comparable(u, "7 days is not a unit but", "m") |> should.be_error
}

pub fn validate_test() {
  let u = reef_ucum.new()
  reef_ucum.validate(u, "m") |> should.be_true
  reef_ucum.validate(u, "kg.m/s2") |> should.be_true
  reef_ucum.validate(u, "10*3/ul") |> should.be_true
  reef_ucum.validate(u, "/m") |> should.be_true
}

pub fn special_temperature_test() {
  let u = reef_ucum.new()
  // 0 °C -> 32 °F
  let assert Ok(f) = reef_ucum.convert(u, 0.0, "Cel", "[degF]")
  should.be_true(close(f, 32.0))
  // 100 °C -> 212 °F
  let assert Ok(f2) = reef_ucum.convert(u, 100.0, "Cel", "[degF]")
  should.be_true(close(f2, 212.0))
  // 37 °C -> 310.15 K
  let assert Ok(k) = reef_ucum.convert(u, 37.0, "Cel", "K")
  should.be_true(close(k, 310.15))
}

pub fn canonical_string_test() {
  let u = reef_ucum.new()
  // N = kg.m/s2 = 1000 g.m.s-2 (dimension order m, g, s).
  reef_ucum.canonical_string(u, "N") |> should.equal(Ok("1.0e3 m.g.s-2"))
}

pub fn search_test() {
  reef_ucum.info("[lb_av]")
  |> should.equal(Ok(reef_ucum.UnitInfo("[lb_av]", "pound", "mass")))
  let masses = reef_ucum.search_by_property("mass")
  should.be_true(list_len(masses) > 5)
  should.be_true(list_len(reef_ucum.search("meter")) > 0)
  should.be_true(list_len(reef_ucum.properties()) > 10)
}

fn list_len(l: List(a)) -> Int {
  case l {
    [] -> 0
    [_, ..r] -> 1 + list_len(r)
  }
}
