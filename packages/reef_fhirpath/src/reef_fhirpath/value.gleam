import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/result
import gleam/string
import reef_fhirpath/model.{type TypeInfo}

/// Core FHIR value types for FHIRPath evaluation
pub type FhirValue {
  // Primitive types
  Boolean(Bool)
  String(String)
  Integer(Int)
  Decimal(Float)
  Date(String)
  // ISO 8601 date
  DateTime(String)
  // ISO 8601 datetime
  Time(String)

  // ISO 8601 time
  // Quantity with unit
  Quantity(value: Float, unit: String)

  // Complex types
  Object(properties: Dict(String, FhirValue))
  Array(items: List(FhirValue))

  // Special values
  Null
  Empty

  // A value carrying a declared FHIR TypeInfo (e.g. a String that is really a
  // FHIR `code`). Transparent to structural operations via `untag`.
  Typed(inner: FhirValue, type_info: TypeInfo)
}

/// Strip any TypeInfo tag, yielding the plain structural value. Idempotent.
pub fn untag(value: FhirValue) -> FhirValue {
  case value {
    Typed(inner, _) -> untag(inner)
    _ -> value
  }
}

/// Attach a TypeInfo tag, replacing any existing one and never double-wrapping.
pub fn tag(value: FhirValue, type_info: TypeInfo) -> FhirValue {
  Typed(untag(value), type_info)
}

/// The declared TypeInfo of a value, if it carries one.
pub fn type_of(value: FhirValue) -> Option(TypeInfo) {
  case value {
    Typed(_, type_info) -> option.Some(type_info)
    _ -> option.None
  }
}

/// Realise a tagged value's structural form from its declared FHIR type: a
/// FHIR `date`/`dateTime`/`time` stored as a String becomes a Date/DateTime/
/// Time; a numeric FHIR primitive stored as a String becomes an Integer/
/// Decimal; a FHIR `boolean` string becomes a Boolean. Everything else (and
/// any untagged value) is just untagged. This lets model-typed primitives take
/// part in value-semantic operations (comparison, arithmetic, equality).
pub fn materialize(value: FhirValue) -> FhirValue {
  case value {
    Typed(inner, type_info) -> {
      let base = untag(inner)
      case string.lowercase(type_info.name), base {
        "date", String(s) -> Date(s)
        "datetime", String(s) | "instant", String(s) -> DateTime(s)
        "time", String(s) -> Time(s)
        "decimal", String(s) ->
          result.unwrap(result.map(float.parse(s), Decimal), base)
        "integer", String(s)
        | "positiveint", String(s)
        | "unsignedint", String(s)
        | "integer64", String(s) ->
          result.unwrap(result.map(int.parse(s), Integer), base)
        "boolean", String("true") -> Boolean(True)
        "boolean", String("false") -> Boolean(False)
        _, _ -> base
      }
    }
    _ -> value
  }
}

/// Collection type for FHIRPath evaluation
pub type Collection =
  List(FhirValue)

// Collection creation and manipulation

/// Create a collection containing a single value
pub fn singleton(value: FhirValue) -> Collection {
  [value]
}

/// Create an empty collection
pub fn empty_collection() -> Collection {
  []
}

/// Append a value to a collection
pub fn append(collection: Collection, value: FhirValue) -> Collection {
  list.append(collection, [value])
}

/// Concatenate two collections
pub fn concat(c1: Collection, c2: Collection) -> Collection {
  list.append(c1, c2)
}

// Collection predicates

/// Check if a collection is empty
pub fn is_empty(collection: Collection) -> Bool {
  case collection {
    [] -> True
    _ -> False
  }
}

/// Check if a collection contains exactly one element
pub fn is_singleton(collection: Collection) -> Bool {
  case collection {
    [_] -> True
    _ -> False
  }
}

/// Count the number of elements in a collection
pub fn count(collection: Collection) -> Int {
  list.length(collection)
}

// Collection access

/// Get the first element of a collection
pub fn first(collection: Collection) -> Result(FhirValue, Nil) {
  case collection {
    [first, ..] -> Ok(first)
    [] -> Error(Nil)
  }
}

/// Get the last element of a collection
pub fn last(collection: Collection) -> Result(FhirValue, Nil) {
  case list.reverse(collection) {
    [last, ..] -> Ok(last)
    [] -> Error(Nil)
  }
}

/// Get element at specific index (0-based)
pub fn get_at(collection: Collection, index: Int) -> Result(FhirValue, Nil) {
  case index >= 0 && index < list.length(collection) {
    True ->
      collection
      |> list.drop(index)
      |> list.first
      |> result.replace_error(Nil)
    False -> Error(Nil)
  }
}

// Type system

/// Get the type name of a value
pub fn get_type(value: FhirValue) -> String {
  case value {
    Boolean(_) -> "Boolean"
    String(_) -> "String"
    Integer(_) -> "Integer"
    Decimal(_) -> "Decimal"
    Date(_) -> "Date"
    DateTime(_) -> "DateTime"
    Time(_) -> "Time"
    Quantity(_, _) -> "Quantity"
    Object(_) -> "Object"
    Array(_) -> "Array"
    Null -> "Null"
    Empty -> "Empty"
    Typed(inner, _) -> get_type(inner)
  }
}

/// Check if a value is of a specific type
pub fn is_type(value: FhirValue, type_name: String) -> Bool {
  get_type(value) == type_name
}

/// Check if a value can be converted to a target type
pub fn can_convert_to(value: FhirValue, target_type: String) -> Bool {
  case value, target_type {
    // String conversions
    String(_), "Integer" -> can_parse_int(value)
    String(_), "Decimal" -> can_parse_float(value)
    String(_), "Boolean" -> can_parse_bool(value)

    // Integer conversions
    Integer(_), "String" -> True
    Integer(_), "Decimal" -> True
    Integer(_), "Boolean" -> True

    // Decimal conversions
    Decimal(_), "String" -> True
    Decimal(_), "Integer" -> True

    // Boolean conversions
    Boolean(_), "String" -> True
    Boolean(_), "Integer" -> True

    // Same type
    _, target -> get_type(value) == target
  }
}

/// Convert a value to a target type
pub fn convert_to(
  value: FhirValue,
  target_type: String,
) -> Result(FhirValue, String) {
  case value, target_type {
    // String conversions
    String(s), "Integer" -> parse_int_value(s)
    String(s), "Decimal" -> parse_float_value(s)
    String(s), "Boolean" -> parse_bool_value(s)

    // Integer conversions
    Integer(i), "String" -> Ok(String(int.to_string(i)))
    Integer(i), "Decimal" -> Ok(Decimal(int.to_float(i)))
    Integer(0), "Boolean" -> Ok(Boolean(False))
    Integer(_), "Boolean" -> Ok(Boolean(True))

    // Decimal conversions
    Decimal(f), "String" -> Ok(String(float.to_string(f)))
    Decimal(f), "Integer" -> Ok(Integer(float.round(f)))

    // Boolean conversions
    Boolean(b), "String" -> Ok(String(bool_to_string(b)))
    Boolean(False), "Integer" -> Ok(Integer(0))
    Boolean(True), "Integer" -> Ok(Integer(1))

    // Same type
    v, target ->
      case get_type(v) == target {
        True -> Ok(v)
        False -> Error("Cannot convert " <> get_type(v) <> " to " <> target)
      }
  }
}

// Helper functions for type conversion

fn can_parse_int(value: FhirValue) -> Bool {
  case value {
    String(s) ->
      case int.parse(s) {
        Ok(_) -> True
        Error(_) -> False
      }
    _ -> False
  }
}

fn can_parse_float(value: FhirValue) -> Bool {
  case value {
    String(s) ->
      case float.parse(s) {
        Ok(_) -> True
        Error(_) -> False
      }
    _ -> False
  }
}

fn can_parse_bool(value: FhirValue) -> Bool {
  case value {
    String(s) ->
      case string.lowercase(s) {
        "true" | "false" -> True
        _ -> False
      }
    _ -> False
  }
}

fn parse_int_value(s: String) -> Result(FhirValue, String) {
  case int.parse(s) {
    Ok(i) -> Ok(Integer(i))
    Error(_) -> Error("Cannot parse '" <> s <> "' as Integer")
  }
}

fn parse_float_value(s: String) -> Result(FhirValue, String) {
  case float.parse(s) {
    Ok(f) -> Ok(Decimal(f))
    Error(_) -> Error("Cannot parse '" <> s <> "' as Decimal")
  }
}

fn parse_bool_value(s: String) -> Result(FhirValue, String) {
  case string.lowercase(s) {
    "true" -> Ok(Boolean(True))
    "false" -> Ok(Boolean(False))
    _ -> Error("Cannot parse '" <> s <> "' as Boolean")
  }
}

fn bool_to_string(b: Bool) -> String {
  case b {
    True -> "true"
    False -> "false"
  }
}

// Collection utility functions

/// Check if all values in a collection are of the same type
pub fn collection_has_uniform_type(collection: Collection) -> Bool {
  case collection {
    [] -> True
    [first, ..rest] -> {
      let first_type = get_type(first)
      list.all(rest, fn(value) { get_type(value) == first_type })
    }
  }
}

/// Filter out null and empty values from a collection
pub fn filter_nulls(collection: Collection) -> Collection {
  list.filter(collection, fn(value) {
    case value {
      Null | Empty -> False
      _ -> True
    }
  })
}

/// Check if a collection contains any null or empty values
pub fn has_nulls(collection: Collection) -> Bool {
  list.any(collection, fn(value) {
    case value {
      Null | Empty -> True
      _ -> False
    }
  })
}
