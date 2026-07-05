import gleeunit
import gleeunit/should
import reef_schema
import reef_schema/validate

pub fn main() {
  gleeunit.main()
}

// A minimal StructureDefinition: Patient with a required `active` boolean,
// a 0..1 `gender` code, and a 0..* `name` HumanName.
const patient_sd = "{
  \"resourceType\": \"StructureDefinition\",
  \"type\": \"Patient\",
  \"kind\": \"resource\",
  \"url\": \"http://hl7.org/fhir/StructureDefinition/Patient\",
  \"snapshot\": { \"element\": [
    { \"path\": \"Patient\", \"min\": 0, \"max\": \"*\" },
    { \"path\": \"Patient.active\", \"min\": 1, \"max\": \"1\", \"type\": [{\"code\":\"boolean\"}] },
    { \"path\": \"Patient.gender\", \"min\": 0, \"max\": \"1\", \"type\": [{\"code\":\"code\"}] },
    { \"path\": \"Patient.name\", \"min\": 0, \"max\": \"*\", \"type\": [{\"code\":\"HumanName\"}] }
  ] }
}"

fn errors(json: String) -> List(validate.Issue) {
  let assert Ok(issues) = reef_schema.validate_against(patient_sd, json)
  filter_errors(issues)
}

fn filter_errors(issues: List(validate.Issue)) -> List(validate.Issue) {
  case issues {
    [] -> []
    [i, ..rest] ->
      case i.severity {
        validate.Violation -> [i, ..filter_errors(rest)]
        validate.Warning -> filter_errors(rest)
      }
  }
}

pub fn valid_test() {
  let r =
    "{\"resourceType\":\"Patient\",\"active\":true,\"gender\":\"female\",\"name\":[{\"family\":\"Doe\"}]}"
  errors(r) |> should.equal([])
}

pub fn missing_required_test() {
  let r = "{\"resourceType\":\"Patient\",\"gender\":\"male\"}"
  let assert [issue] = errors(r)
  issue.path |> should.equal("Patient.active")
}

pub fn wrong_type_test() {
  // active must be boolean, given a string
  let r = "{\"resourceType\":\"Patient\",\"active\":\"yes\"}"
  let assert [issue] = errors(r)
  issue.path |> should.equal("Patient.active")
}

pub fn wrong_resource_type_test() {
  let r = "{\"resourceType\":\"Observation\",\"active\":true}"
  let assert [issue] = errors(r)
  issue.path |> should.equal("resourceType")
}

pub fn cardinality_test() {
  // gender is 0..1 but given an array
  let r =
    "{\"resourceType\":\"Patient\",\"active\":true,\"gender\":[\"male\",\"female\"]}"
  let assert [issue] = errors(r)
  issue.path |> should.equal("Patient.gender")
}

pub fn unknown_element_is_warning_not_error_test() {
  let r = "{\"resourceType\":\"Patient\",\"active\":true,\"nope\":1}"
  errors(r) |> should.equal([])
  let assert Ok(issues) = reef_schema.validate_against(patient_sd, r)
  reef_schema.is_valid(issues) |> should.be_true
}
