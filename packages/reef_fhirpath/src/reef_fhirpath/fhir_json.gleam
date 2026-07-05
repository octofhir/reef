import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import reef_fhirpath/value.{type Collection, type FhirValue}

/// Simple JSON-like value for basic parsing without external dependencies
pub type SimpleJson {
  JsonNull
  JsonBool(Bool)
  JsonString(String)
  JsonInt(Int)
  JsonFloat(Float)
  JsonArray(List(SimpleJson))
  JsonObject(dict.Dict(String, SimpleJson))
}

/// Convert SimpleJson to FhirValue
pub fn from_simple_json(json: SimpleJson) -> FhirValue {
  case json {
    JsonNull -> value.Null
    JsonBool(b) -> value.Boolean(b)
    JsonString(s) -> value.String(s)
    JsonInt(i) -> value.Integer(i)
    JsonFloat(f) -> value.Decimal(f)
    JsonArray(items) -> value.Array(list.map(items, from_simple_json))
    JsonObject(properties) -> {
      let fhir_properties =
        dict.to_list(properties)
        |> list.map(fn(pair) { #(pair.0, from_simple_json(pair.1)) })
        |> dict.from_list
      value.Object(fhir_properties)
    }
  }
}

/// Convert FhirValue to SimpleJson
pub fn to_simple_json(fhir_value: FhirValue) -> SimpleJson {
  case fhir_value {
    value.Boolean(b) -> JsonBool(b)
    value.String(s) -> JsonString(s)
    value.Integer(i) -> JsonInt(i)
    value.Decimal(f) -> JsonFloat(f)
    value.Date(s) -> JsonString(s)
    value.DateTime(s) -> JsonString(s)
    value.Time(s) -> JsonString(s)
    value.Quantity(val, unit) -> {
      let properties =
        dict.new()
        |> dict.insert("value", JsonFloat(val))
        |> dict.insert("unit", JsonString(unit))
      JsonObject(properties)
    }
    value.Object(properties) -> {
      let json_properties =
        dict.to_list(properties)
        |> list.map(fn(pair) { #(pair.0, to_simple_json(pair.1)) })
        |> dict.from_list
      JsonObject(json_properties)
    }
    value.Array(items) -> JsonArray(list.map(items, to_simple_json))
    value.Null -> JsonNull
    value.Empty -> JsonNull
    value.Typed(inner, _) -> to_simple_json(inner)
  }
}

/// Create a basic FHIR resource for testing
pub fn create_patient_resource(active: Bool, name: String) -> FhirValue {
  let properties =
    dict.new()
    |> dict.insert("resourceType", value.String("Patient"))
    |> dict.insert("active", value.Boolean(active))
    |> dict.insert(
      "name",
      value.Array([
        value.Object(
          dict.new()
          |> dict.insert("use", value.String("official"))
          |> dict.insert("given", value.Array([value.String(name)])),
        ),
      ]),
    )

  value.Object(properties)
}

/// Create a simple observation resource for testing
pub fn create_observation_resource(
  status: String,
  value_quantity: Float,
  unit: String,
) -> FhirValue {
  let properties =
    dict.new()
    |> dict.insert("resourceType", value.String("Observation"))
    |> dict.insert("status", value.String(status))
    |> dict.insert("valueQuantity", value.Quantity(value_quantity, unit))

  value.Object(properties)
}

/// Extract a specific property from a FHIR resource
pub fn extract_property(
  resource: FhirValue,
  property: String,
) -> Result(FhirValue, String) {
  case resource {
    value.Object(properties) ->
      case dict.get(properties, property) {
        Ok(prop_value) -> Ok(prop_value)
        Error(_) -> Error("Property '" <> property <> "' not found")
      }
    _ -> Error("Cannot extract property from non-object value")
  }
}

/// Extract nested property using dot notation (e.g., "name.given")
pub fn extract_nested_property(
  resource: FhirValue,
  path: String,
) -> Result(FhirValue, String) {
  let parts = string.split(path, ".")
  extract_nested_helper(resource, parts)
}

fn extract_nested_helper(
  resource: FhirValue,
  path_parts: List(String),
) -> Result(FhirValue, String) {
  case path_parts {
    [] -> Ok(resource)
    [part, ..rest] -> {
      case extract_property(resource, part) {
        Ok(next_value) -> extract_nested_helper(next_value, rest)
        Error(e) -> Error(e)
      }
    }
  }
}

/// Convert Collection to SimpleJson array
pub fn collection_to_json(collection: Collection) -> SimpleJson {
  JsonArray(list.map(collection, to_simple_json))
}

/// Simple toString for SimpleJson (for testing purposes)
pub fn simple_json_to_string(json: SimpleJson) -> String {
  case json {
    JsonNull -> "null"
    JsonBool(True) -> "true"
    JsonBool(False) -> "false"
    JsonString(s) -> "\"" <> s <> "\""
    JsonInt(i) -> int.to_string(i)
    JsonFloat(f) -> float.to_string(f)
    JsonArray(items) ->
      "[" <> string.join(list.map(items, simple_json_to_string), ",") <> "]"
    JsonObject(properties) -> {
      let pairs =
        dict.to_list(properties)
        |> list.map(fn(pair) {
          "\"" <> pair.0 <> "\":" <> simple_json_to_string(pair.1)
        })
      "{" <> string.join(pairs, ",") <> "}"
    }
  }
}
