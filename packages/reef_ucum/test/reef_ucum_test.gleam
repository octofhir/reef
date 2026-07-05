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
