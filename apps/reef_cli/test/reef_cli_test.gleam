import gleeunit
import gleeunit/should
import reef_fhirpath

pub fn main() {
  gleeunit.main()
}

// The CLI is a thin shell over reef_fhirpath; smoke-test that the wiring
// (path dependency + public API) is intact.
pub fn parse_wiring_test() {
  reef_fhirpath.parse("Patient.name")
  |> should.be_ok
}
