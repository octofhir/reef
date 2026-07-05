//// reef_schema — FHIR resource validation against StructureDefinitions.
////
//// Distil a StructureDefinition into a nested `Schema` (a FHIRSchema: element
//// tree with backbone nesting + choice expansion), then validate a resource
//// against it (resource type, required elements, cardinality, primitive
//// types, choice fields, patterns, unknown elements) at every depth. Named
//// complex types are validated by recursing through a `Resolver`. Ideas from
//// octofhir/fhirschema.

import reef_fhirpath/json as fjson
import reef_schema/schema.{type Schema}
import reef_schema/validate.{type Issue, type Resolver}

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

/// Validate a resource JSON string against a parsed schema, recursing into
/// named complex types via `resolver` (e.g. one backed by reef_canonical).
pub fn validate_json_with(
  sch: Schema,
  resource_json: String,
  resolver: Resolver,
) -> Result(List(Issue), ValidationError) {
  case fjson.parse(resource_json) {
    Ok(resource) -> Ok(validate.validate_with(sch, resource, resolver))
    Error(e) -> Error(BadResource(e))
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
