//// Validate a FHIR resource (parsed to `FhirValue`) against a `Schema`:
//// resource type, required elements, top-level cardinality, primitive types
//// and unknown elements. Deep validation of nested complex types is future
//// work — this checks the resource's own top-level structure.

import gleam/dict
import gleam/list
import gleam/string
import reef_fhirpath/value.{type FhirValue}
import reef_schema/schema.{type Element, type Schema, Bounded, Unbounded}

pub type Severity {
  Violation
  Warning
}

pub type Issue {
  Issue(severity: Severity, path: String, message: String)
}

/// Validate a resource against a schema, returning all issues (empty = valid).
pub fn validate(sch: Schema, resource: FhirValue) -> List(Issue) {
  case resource {
    value.Object(props) -> validate_object(sch, props)
    _ -> [Issue(Violation, sch.type_name, "resource must be a JSON object")]
  }
}

fn validate_object(
  sch: Schema,
  props: dict.Dict(String, FhirValue),
) -> List(Issue) {
  let elements = schema.top_level(sch)
  list.flatten([
    check_resource_type(sch, props),
    list.flat_map(elements, fn(e) { check_element(sch, e, props) }),
    check_unknown(sch, elements, props),
  ])
}

fn check_resource_type(
  sch: Schema,
  props: dict.Dict(String, FhirValue),
) -> List(Issue) {
  case dict.get(props, "resourceType") {
    Ok(value.String(rt)) if rt == sch.type_name -> []
    Ok(value.String(rt)) -> [
      Issue(
        Violation,
        "resourceType",
        "resourceType is '"
          <> rt
          <> "' but schema is for '"
          <> sch.type_name
          <> "'",
      ),
    ]
    // Non-resource schemas (complex types) have no resourceType.
    _ ->
      case sch.kind {
        "resource" -> [
          Issue(Violation, "resourceType", "missing resourceType"),
        ]
        _ -> []
      }
  }
}

fn check_element(
  sch: Schema,
  e: Element,
  props: dict.Dict(String, FhirValue),
) -> List(Issue) {
  let field = schema.field_name(e.path)
  case string.ends_with(field, "[x]") {
    // Choice element — presence/type handled loosely (skip strict checks).
    True -> []
    False ->
      case dict.get(props, field) {
        Error(_) ->
          case e.min > 0 {
            True -> [
              Issue(
                Violation,
                e.path,
                "missing required element '" <> field <> "'",
              ),
            ]
            False -> []
          }
        Ok(v) ->
          list.flatten([
            check_cardinality(e, field, v),
            check_type(e, field, v),
          ])
      }
  }
}

fn check_cardinality(e: Element, field: String, v: FhirValue) -> List(Issue) {
  case e.max, v {
    Bounded(1), value.Array(_) -> [
      Issue(
        Violation,
        e.path,
        "'" <> field <> "' is 0..1 but has multiple values",
      ),
    ]
    _, _ -> []
  }
}

fn check_type(e: Element, field: String, v: FhirValue) -> List(Issue) {
  case e.types {
    // No declared type (e.g. the root) — nothing to check.
    [] -> []
    types ->
      case v {
        value.Array(items) ->
          list.flat_map(items, fn(item) { type_issue(e, field, item, types) })
        single -> type_issue(e, field, single, types)
      }
  }
}

fn type_issue(
  e: Element,
  field: String,
  v: FhirValue,
  types: List(String),
) -> List(Issue) {
  case list.any(types, fn(code) { matches(v, code) }) {
    True -> []
    False -> [
      Issue(
        Violation,
        e.path,
        "'"
          <> field
          <> "' has wrong type "
          <> kind_name(v)
          <> " (expected "
          <> string.join(types, "|")
          <> ")",
      ),
    ]
  }
}

/// Does a value match a FHIR type code? Primitives are checked precisely;
/// complex types only require an object.
fn matches(v: FhirValue, code: String) -> Bool {
  case primitive_kind(code) {
    Ok("boolean") -> is_boolean(v)
    Ok("integer") -> is_integer(v)
    Ok("decimal") -> is_number(v)
    Ok("string") -> is_string(v)
    Ok(_) -> True
    // Complex type — expect an object.
    Error(_) -> is_object(v)
  }
}

fn primitive_kind(code: String) -> Result(String, Nil) {
  case code {
    "boolean" -> Ok("boolean")
    "integer" | "unsignedInt" | "positiveInt" | "integer64" -> Ok("integer")
    "decimal" -> Ok("decimal")
    "string"
    | "code"
    | "id"
    | "uri"
    | "url"
    | "canonical"
    | "oid"
    | "uuid"
    | "markdown"
    | "base64Binary"
    | "date"
    | "dateTime"
    | "time"
    | "instant"
    | "xhtml"
    | "http://hl7.org/fhirpath/System.String" -> Ok("string")
    _ -> Error(Nil)
  }
}

fn check_unknown(
  sch: Schema,
  elements: List(Element),
  props: dict.Dict(String, FhirValue),
) -> List(Issue) {
  let known = known_names(elements)
  dict.keys(props)
  |> list.filter(fn(k) {
    k != "resourceType"
    && !string.starts_with(k, "_")
    && !list.contains(known, k)
    && !starts_with_choice(k, elements)
  })
  |> list.map(fn(k) {
    Issue(Warning, sch.type_name <> "." <> k, "unknown element '" <> k <> "'")
  })
}

fn known_names(elements: List(Element)) -> List(String) {
  list.filter_map(elements, fn(e) {
    let f = schema.field_name(e.path)
    case string.ends_with(f, "[x]") {
      True -> Error(Nil)
      False -> Ok(f)
    }
  })
}

/// A field like `deceasedBoolean` matches a `deceased[x]` choice element.
fn starts_with_choice(field: String, elements: List(Element)) -> Bool {
  list.any(elements, fn(e) {
    let f = schema.field_name(e.path)
    case string.ends_with(f, "[x]") {
      True -> string.starts_with(field, string.drop_end(f, 3))
      False -> False
    }
  })
}

// --- value kind helpers ---

fn is_boolean(v: FhirValue) -> Bool {
  case v {
    value.Boolean(_) -> True
    _ -> False
  }
}

fn is_integer(v: FhirValue) -> Bool {
  case v {
    value.Integer(_) -> True
    _ -> False
  }
}

fn is_number(v: FhirValue) -> Bool {
  case v {
    value.Integer(_) | value.Decimal(_) -> True
    _ -> False
  }
}

fn is_string(v: FhirValue) -> Bool {
  case v {
    value.String(_) -> True
    _ -> False
  }
}

fn is_object(v: FhirValue) -> Bool {
  case v {
    value.Object(_) -> True
    _ -> False
  }
}

fn kind_name(v: FhirValue) -> String {
  case v {
    value.Boolean(_) -> "boolean"
    value.Integer(_) -> "integer"
    value.Decimal(_) -> "decimal"
    value.String(_) -> "string"
    value.Object(_) -> "object"
    value.Array(_) -> "array"
    _ -> "value"
  }
}
