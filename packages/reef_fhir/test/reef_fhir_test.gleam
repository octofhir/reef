import gleam/option
import gleeunit
import gleeunit/should
import reef_fhir/r4

pub fn main() {
  gleeunit.main()
}

/// The generated types compile and can be constructed with the expected field
/// shapes: optional scalars as Option, repeating elements as List, choice
/// elements split into typed variants, complex types resolved to their records.
pub fn construct_patient_test() {
  let patient =
    r4.Patient(
      active: option.Some(True),
      address: [],
      birth_date: option.Some("1990-01-01"),
      communication: [],
      contact: [],
      contained: [],
      deceased_boolean: option.None,
      deceased_date_time: option.None,
      extension: [],
      gender: option.Some("female"),
      general_practitioner: [],
      id: option.None,
      identifier: [],
      implicit_rules: option.None,
      language: option.None,
      link: [],
      managing_organization: option.None,
      marital_status: option.None,
      meta: option.None,
      modifier_extension: [],
      multiple_birth_boolean: option.None,
      multiple_birth_integer: option.None,
      name: [],
      photo: [],
      telecom: [],
      text: option.None,
    )

  patient.active |> should.equal(option.Some(True))
  patient.birth_date |> should.equal(option.Some("1990-01-01"))
  patient.name |> should.equal([])
}
