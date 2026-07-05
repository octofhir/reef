//// reef_schema — FHIR resource validation against StructureDefinitions.
////
//// Distil a StructureDefinition into a compact `Schema`, then validate a
//// resource against it (resource type, required elements, top-level
//// cardinality, primitive types, unknown elements). Ideas from
//// octofhir/fhirschema.

import reef_fhirpath/json as fjson
import reef_schema/schema.{type Schema}
import reef_schema/validate.{type Issue}

pub type ValidationError {
  BadSchema(String)
  BadResource(String)
}

/// Parse a StructureDefinition JSON string into a validation schema.
pub fn schema_from_json(sd_json: String) -> Result(Schema, String) {
  schema.parse(sd_json)
}

/// Validate a resource JSON string against a parsed schema.
pub fn validate_json(
  sch: Schema,
  resource_json: String,
) -> Result(List(Issue), ValidationError) {
  case fjson.parse(resource_json) {
    Ok(resource) -> Ok(validate.validate(sch, resource))
    Error(e) -> Error(BadResource(e))
  }
}

/// Validate a resource JSON string against a StructureDefinition JSON string.
pub fn validate_against(
  sd_json: String,
  resource_json: String,
) -> Result(List(Issue), ValidationError) {
  case schema.parse(sd_json) {
    Ok(sch) -> validate_json(sch, resource_json)
    Error(e) -> Error(BadSchema(e))
  }
}

/// True when no error-severity issues were found.
pub fn is_valid(issues: List(Issue)) -> Bool {
  case list_any_error(issues) {
    True -> False
    False -> True
  }
}

fn list_any_error(issues: List(Issue)) -> Bool {
  case issues {
    [] -> False
    [i, ..rest] ->
      case i.severity {
        validate.Violation -> True
        validate.Warning -> list_any_error(rest)
      }
  }
}
