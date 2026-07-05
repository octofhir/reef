import gleeunit
import gleeunit/should
import reef_fhirpath/json as fjson
import reef_schema
import reef_schema/schema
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

// A richer SD exercising backbone nesting, choice[x] and a pattern.
//   Patient.contact (0..*) BackboneElement with a required
//     Patient.contact.relationship code and a Patient.contact.name HumanName.
//   Patient.deceased[x] : boolean | dateTime  (choice)
//   Patient.maritalStatus with a fixed `code` inside (pattern demo omitted;
//     we test the choice + backbone here).
const rich_sd = "{
  \"resourceType\": \"StructureDefinition\",
  \"type\": \"Patient\",
  \"kind\": \"resource\",
  \"url\": \"http://hl7.org/fhir/StructureDefinition/Patient\",
  \"snapshot\": { \"element\": [
    { \"path\": \"Patient\", \"min\": 0, \"max\": \"*\" },
    { \"path\": \"Patient.active\", \"min\": 0, \"max\": \"1\", \"type\": [{\"code\":\"boolean\"}] },
    { \"path\": \"Patient.deceased[x]\", \"min\": 0, \"max\": \"1\", \"type\": [{\"code\":\"boolean\"},{\"code\":\"dateTime\"}] },
    { \"path\": \"Patient.name\", \"min\": 0, \"max\": \"*\", \"type\": [{\"code\":\"HumanName\"}] },
    { \"path\": \"Patient.contact\", \"min\": 0, \"max\": \"*\", \"type\": [{\"code\":\"BackboneElement\"}] },
    { \"path\": \"Patient.contact.relationship\", \"min\": 1, \"max\": \"1\", \"type\": [{\"code\":\"code\"}] },
    { \"path\": \"Patient.contact.gender\", \"min\": 0, \"max\": \"1\", \"type\": [{\"code\":\"code\"}] }
  ] }
}"

// A minimal HumanName complex type, for resolver-based recursion.
const human_name_sd = "{
  \"resourceType\": \"StructureDefinition\",
  \"type\": \"HumanName\",
  \"kind\": \"complex-type\",
  \"url\": \"http://hl7.org/fhir/StructureDefinition/HumanName\",
  \"snapshot\": { \"element\": [
    { \"path\": \"HumanName\", \"min\": 0, \"max\": \"*\" },
    { \"path\": \"HumanName.family\", \"min\": 0, \"max\": \"1\", \"type\": [{\"code\":\"string\"}] },
    { \"path\": \"HumanName.given\", \"min\": 0, \"max\": \"*\", \"type\": [{\"code\":\"string\"}] }
  ] }
}"

fn rich_errors(json: String) -> List(validate.Issue) {
  let assert Ok(sch) = schema.parse(rich_sd)
  let assert Ok(resource) = fjson.parse(json)
  filter_errors(validate.validate(sch, resource))
}

pub fn choice_valid_test() {
  let r = "{\"resourceType\":\"Patient\",\"deceasedBoolean\":true}"
  rich_errors(r) |> should.equal([])
}

pub fn choice_wrong_type_test() {
  // deceasedBoolean must be boolean, given a string
  let r = "{\"resourceType\":\"Patient\",\"deceasedDateTime\":\"2020-01-01\"}"
  rich_errors(r) |> should.equal([])
  let r2 = "{\"resourceType\":\"Patient\",\"deceasedBoolean\":\"nope\"}"
  let assert [issue] = rich_errors(r2)
  issue.path |> should.equal("Patient.deceasedBoolean")
}

pub fn backbone_missing_required_child_test() {
  // contact present but its required `relationship` is missing
  let r = "{\"resourceType\":\"Patient\",\"contact\":[{\"gender\":\"female\"}]}"
  let assert [issue] = rich_errors(r)
  issue.path |> should.equal("Patient.contact.relationship")
}

pub fn backbone_child_wrong_type_test() {
  let r =
    "{\"resourceType\":\"Patient\",\"contact\":[{\"relationship\":\"parent\",\"gender\":42}]}"
  let assert [issue] = rich_errors(r)
  issue.path |> should.equal("Patient.contact.gender")
}

pub fn backbone_child_cardinality_test() {
  // contact.gender is 0..1 but given an array
  let r =
    "{\"resourceType\":\"Patient\",\"contact\":[{\"relationship\":\"parent\",\"gender\":[\"a\",\"b\"]}]}"
  let assert [issue] = rich_errors(r)
  issue.path |> should.equal("Patient.contact.gender")
}

pub fn complex_type_resolver_recurses_test() {
  let resolver = fn(type_name: String) -> Result(schema.Schema, Nil) {
    case type_name {
      "HumanName" -> schema.parse(human_name_sd) |> to_nil
      _ -> Error(Nil)
    }
  }
  let assert Ok(sch) = schema.parse(rich_sd)
  // name.given must be string; give it an integer -> recursion finds it
  let assert Ok(resource) =
    fjson.parse(
      "{\"resourceType\":\"Patient\",\"name\":[{\"family\":\"Doe\",\"given\":[1]}]}",
    )
  let assert [issue] =
    filter_errors(validate.validate_with(sch, resource, resolver))
  issue.path |> should.equal("Patient.name.given")
}

fn to_nil(r: Result(a, String)) -> Result(a, Nil) {
  case r {
    Ok(x) -> Ok(x)
    Error(_) -> Error(Nil)
  }
}

// An SD carrying a root FHIRPath invariant: a Patient must have a name.
const constrained_sd = "{
  \"resourceType\": \"StructureDefinition\",
  \"type\": \"Patient\",
  \"kind\": \"resource\",
  \"url\": \"http://example.org/Patient\",
  \"snapshot\": { \"element\": [
    { \"path\": \"Patient\", \"min\": 0, \"max\": \"*\", \"constraint\": [
      { \"key\": \"pat-1\", \"severity\": \"error\", \"human\": \"a patient must have a name\", \"expression\": \"name.exists()\" }
    ] },
    { \"path\": \"Patient.name\", \"min\": 0, \"max\": \"*\", \"type\": [{\"code\":\"string\"}] }
  ] }
}"

fn constrained_errors(json: String) -> List(validate.Issue) {
  let assert Ok(sch) = schema.parse(constrained_sd)
  let assert Ok(resource) = fjson.parse(json)
  filter_errors(validate.validate(sch, resource))
}

pub fn constraint_satisfied_test() {
  let r = "{\"resourceType\":\"Patient\",\"name\":[\"Jane\"]}"
  constrained_errors(r) |> should.equal([])
}

pub fn constraint_violated_test() {
  let r = "{\"resourceType\":\"Patient\"}"
  let assert [issue] = constrained_errors(r)
  issue.path |> should.equal("Patient")
}

// SD with typed primitives to exercise FHIR format/range validation.
const primitives_sd = "{
  \"resourceType\": \"StructureDefinition\",
  \"type\": \"Obs\",
  \"kind\": \"resource\",
  \"url\": \"http://example.org/Obs\",
  \"snapshot\": { \"element\": [
    { \"path\": \"Obs\", \"min\": 0, \"max\": \"*\" },
    { \"path\": \"Obs.when\", \"min\": 0, \"max\": \"1\", \"type\": [{\"code\":\"date\"}] },
    { \"path\": \"Obs.status\", \"min\": 0, \"max\": \"1\", \"type\": [{\"code\":\"code\"}] },
    { \"path\": \"Obs.count\", \"min\": 0, \"max\": \"1\", \"type\": [{\"code\":\"positiveInt\"}] }
  ] }
}"

fn prim_errors(json: String) -> List(validate.Issue) {
  let assert Ok(sch) = schema.parse(primitives_sd)
  let assert Ok(resource) = fjson.parse(json)
  filter_errors(validate.validate(sch, resource))
}

pub fn valid_primitives_test() {
  let r =
    "{\"resourceType\":\"Obs\",\"when\":\"2024-02-29\",\"status\":\"final\",\"count\":3}"
  prim_errors(r) |> should.equal([])
}

pub fn invalid_calendar_date_test() {
  // 2023 is not a leap year -> Feb 29 invalid
  let r = "{\"resourceType\":\"Obs\",\"when\":\"2023-02-29\"}"
  let assert [issue] = prim_errors(r)
  issue.code |> should.equal(validate.code_invalid_value)
  issue.path |> should.equal("Obs.when")
}

pub fn malformed_date_test() {
  let r = "{\"resourceType\":\"Obs\",\"when\":\"not-a-date\"}"
  let assert [issue] = prim_errors(r)
  issue.code |> should.equal(validate.code_invalid_value)
}

pub fn code_regex_test() {
  // leading whitespace violates the code regex
  let r = "{\"resourceType\":\"Obs\",\"status\":\" final\"}"
  let assert [issue] = prim_errors(r)
  issue.code |> should.equal(validate.code_invalid_value)
  issue.path |> should.equal("Obs.status")
}

pub fn positive_int_range_test() {
  let r = "{\"resourceType\":\"Obs\",\"count\":0}"
  let assert [issue] = prim_errors(r)
  issue.code |> should.equal(validate.code_invalid_value)
  issue.path |> should.equal("Obs.count")
}

pub fn wrong_type_has_code_test() {
  let r = "{\"resourceType\":\"Obs\",\"count\":\"three\"}"
  let assert [issue] = prim_errors(r)
  issue.code |> should.equal(validate.code_wrong_type)
}

// --- primitive-extension (_field) siblings ---

pub fn valid_primitive_extension_test() {
  let r =
    "{\"resourceType\":\"Obs\",\"when\":\"2024-01-01\",\"_when\":{\"id\":\"x1\"}}"
  prim_errors(r) |> should.equal([])
}

pub fn underscore_no_sibling_test() {
  let r = "{\"resourceType\":\"Obs\",\"_nope\":{\"id\":\"x\"}}"
  let assert [issue] = prim_errors(r)
  issue.code |> should.equal(validate.code_unknown_element)
  issue.path |> should.equal("Obs._nope")
}

pub fn underscore_not_object_test() {
  let r =
    "{\"resourceType\":\"Obs\",\"when\":\"2024-01-01\",\"_when\":\"oops\"}"
  let assert [issue] = prim_errors(r)
  issue.code |> should.equal(validate.code_wrong_type)
  issue.path |> should.equal("Obs._when")
}

pub fn underscore_empty_object_ele1_test() {
  let r = "{\"resourceType\":\"Obs\",\"when\":\"2024-01-01\",\"_when\":{}}"
  let assert [issue] = prim_errors(r)
  issue.code |> should.equal(validate.code_constraint)
}

pub fn underscore_unknown_key_test() {
  let r =
    "{\"resourceType\":\"Obs\",\"when\":\"2024-01-01\",\"_when\":{\"bogus\":1}}"
  let assert [issue] = prim_errors(r)
  issue.code |> should.equal(validate.code_unknown_element)
  issue.path |> should.equal("Obs._when")
}

pub fn underscore_unexpected_array_test() {
  // when is scalar (0..1), so _when must be an object not an array
  let r =
    "{\"resourceType\":\"Obs\",\"when\":\"2024-01-01\",\"_when\":[{\"id\":\"x\"}]}"
  let assert [issue] = prim_errors(r)
  issue.code |> should.equal(validate.code_unexpected_array)
}

// --- Reference structural validation ---

const ref_sd = "{
  \"resourceType\": \"StructureDefinition\",
  \"type\": \"Obs\",
  \"kind\": \"resource\",
  \"url\": \"http://example.org/Obs\",
  \"snapshot\": { \"element\": [
    { \"path\": \"Obs\", \"min\": 0, \"max\": \"*\" },
    { \"path\": \"Obs.subject\", \"min\": 0, \"max\": \"1\", \"type\": [{\"code\":\"Reference\"}] }
  ] }
}"

fn ref_errors(json: String) -> List(validate.Issue) {
  let assert Ok(sch) = schema.parse(ref_sd)
  let assert Ok(resource) = fjson.parse(json)
  filter_errors(validate.validate(sch, resource))
}

pub fn valid_reference_test() {
  let r =
    "{\"resourceType\":\"Obs\",\"subject\":{\"reference\":\"Patient/123\"}}"
  ref_errors(r) |> should.equal([])
}

pub fn empty_reference_test() {
  let r = "{\"resourceType\":\"Obs\",\"subject\":{\"foo\":\"bar\"}}"
  let assert [issue] = ref_errors(r)
  issue.code |> should.equal(validate.code_cardinality)
  issue.path |> should.equal("Obs.subject")
}

pub fn reference_not_object_test() {
  let r = "{\"resourceType\":\"Obs\",\"subject\":\"Patient/123\"}"
  let assert [issue] = ref_errors(r)
  issue.code |> should.equal(validate.code_wrong_type)
}

// --- slicing ---
// Obs.extension sliced (closed) by url: slice `foo` (1..1, url=http://foo)
// and slice `bar` (0..1, url=http://bar).
const sliced_sd = "{
  \"resourceType\": \"StructureDefinition\",
  \"type\": \"Obs\",
  \"kind\": \"resource\",
  \"url\": \"http://example.org/Obs\",
  \"snapshot\": { \"element\": [
    { \"id\": \"Obs\", \"path\": \"Obs\", \"min\": 0, \"max\": \"*\" },
    { \"id\": \"Obs.extension\", \"path\": \"Obs.extension\", \"min\": 0, \"max\": \"*\", \"type\": [{\"code\":\"Extension\"}],
      \"slicing\": { \"rules\": \"closed\", \"discriminator\": [{\"type\":\"value\",\"path\":\"url\"}] } },
    { \"id\": \"Obs.extension:foo\", \"path\": \"Obs.extension\", \"sliceName\": \"foo\", \"min\": 1, \"max\": \"1\", \"type\": [{\"code\":\"Extension\"}] },
    { \"id\": \"Obs.extension:foo.url\", \"path\": \"Obs.extension.url\", \"min\": 1, \"max\": \"1\", \"fixedUri\": \"http://foo\" },
    { \"id\": \"Obs.extension:bar\", \"path\": \"Obs.extension\", \"sliceName\": \"bar\", \"min\": 0, \"max\": \"1\", \"type\": [{\"code\":\"Extension\"}] },
    { \"id\": \"Obs.extension:bar.url\", \"path\": \"Obs.extension.url\", \"min\": 1, \"max\": \"1\", \"fixedUri\": \"http://bar\" }
  ] }
}"

fn sliced_errors(json: String) -> List(validate.Issue) {
  let assert Ok(sch) = schema.parse(sliced_sd)
  let assert Ok(resource) = fjson.parse(json)
  filter_errors(validate.validate(sch, resource))
}

pub fn slicing_valid_test() {
  let r =
    "{\"resourceType\":\"Obs\",\"extension\":[{\"url\":\"http://foo\",\"valueString\":\"x\"},{\"url\":\"http://bar\"}]}"
  sliced_errors(r) |> should.equal([])
}

pub fn slicing_min_cardinality_test() {
  // foo is 1..1 but absent
  let r = "{\"resourceType\":\"Obs\",\"extension\":[{\"url\":\"http://bar\"}]}"
  let assert [issue] = sliced_errors(r)
  issue.code |> should.equal(validate.code_slice_cardinality)
}

pub fn slicing_closed_unmatched_test() {
  let r =
    "{\"resourceType\":\"Obs\",\"extension\":[{\"url\":\"http://foo\"},{\"url\":\"http://other\"}]}"
  let assert [issue] = sliced_errors(r)
  issue.code |> should.equal(validate.code_slicing_unmatched)
  issue.path |> should.equal("Obs.extension[1]")
}

pub fn slicing_max_cardinality_test() {
  let r =
    "{\"resourceType\":\"Obs\",\"extension\":[{\"url\":\"http://foo\"},{\"url\":\"http://foo\"}]}"
  let assert [issue] = sliced_errors(r)
  issue.code |> should.equal(validate.code_slice_cardinality)
}
